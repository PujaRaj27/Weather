//
//  ViewController.swift
//  WeatherApp
//
//  Created by PujaRaj on 07/08/25.
//

import UIKit
import Foundation


class ViewController: UIViewController {
    
             // UI //
    let scrollView = UIScrollView()
        let refreshControl = UIRefreshControl()
        
        let cityTextField: UITextField = {
            let tf = UITextField()
            tf.placeholder = "Enter city name"
            tf.borderStyle = .roundedRect
            tf.translatesAutoresizingMaskIntoConstraints = false
            return tf
        }()
    
    
    
    let getWeatherButton: UIButton = {
            let btn = UIButton(type: .system)
            btn.setTitle("Get Weather", for: .normal)
            btn.translatesAutoresizingMaskIntoConstraints = false
            return btn
        }()
        
        let cityLabel: UILabel = {
            let label = UILabel()
            label.font = UIFont.boldSystemFont(ofSize: 24)
            label.textAlignment = .center
            label.numberOfLines = 0
            label.translatesAutoresizingMaskIntoConstraints = false
            return label
        }()
    
    let tempLabel: UILabel = {
            let label = UILabel()
            label.font = UIFont.systemFont(ofSize: 60)
            label.textAlignment = .center
            label.translatesAutoresizingMaskIntoConstraints = false
            return label
        }()
        
        let conditionLabel: UILabel = {
            let label = UILabel()
            label.font = UIFont.systemFont(ofSize: 20)
            label.textAlignment = .center
            label.textColor = .gray
            label.translatesAutoresizingMaskIntoConstraints = false
            return label
        }()
    
    let iconImageView: UIImageView = {
            let iv = UIImageView()
            iv.contentMode = .scaleAspectFit
            iv.translatesAutoresizingMaskIntoConstraints = false
            return iv
        }()
        
        let activityIndicator: UIActivityIndicatorView = {
            let ai = UIActivityIndicatorView(style: .large)
            ai.hidesWhenStopped = true
            ai.translatesAutoresizingMaskIntoConstraints = false
            return ai
        }()
    
    
        
    let viewModel = WeatherViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        view.backgroundColor = .white
                
                setupViews()
                setupConstraints()
                setupBindings()
                
                if let lastCity = UserDefaults.standard.string(forKey: "lastCity") {
                    cityTextField.text = lastCity
                    viewModel.city = lastCity
                    fetchWeather()
                }
    }
    
    func setupViews() {
           scrollView.translatesAutoresizingMaskIntoConstraints = false
           view.addSubview(scrollView)
           scrollView.addSubview(cityTextField)
           scrollView.addSubview(getWeatherButton)
           scrollView.addSubview(cityLabel)
           scrollView.addSubview(tempLabel)
           scrollView.addSubview(conditionLabel)
           scrollView.addSubview(iconImageView)
           scrollView.addSubview(activityIndicator)
           
           refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
           scrollView.refreshControl = refreshControl
           
           getWeatherButton.addTarget(self, action: #selector(getWeatherTapped), for: .touchUpInside)
       }
       
       func setupConstraints() {
           NSLayoutConstraint.activate([
               scrollView.topAnchor.constraint(equalTo: view.topAnchor),
               scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
               scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
               scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
               
               cityTextField.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 60),
               cityTextField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
               cityTextField.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
               cityTextField.heightAnchor.constraint(equalToConstant: 40),
               
               getWeatherButton.topAnchor.constraint(equalTo: cityTextField.bottomAnchor, constant: 20),
               getWeatherButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
               
               cityLabel.topAnchor.constraint(equalTo: getWeatherButton.bottomAnchor, constant: 40),
               cityLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
               cityLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
               
               tempLabel.topAnchor.constraint(equalTo: cityLabel.bottomAnchor, constant: 20),
               tempLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
               
               conditionLabel.topAnchor.constraint(equalTo: tempLabel.bottomAnchor, constant: 10),
               conditionLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
               
               iconImageView.topAnchor.constraint(equalTo: conditionLabel.bottomAnchor, constant: 20),
               iconImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
               iconImageView.widthAnchor.constraint(equalToConstant: 100),
               iconImageView.heightAnchor.constraint(equalToConstant: 100),
               
               activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
               activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
           ])
       }
    
    func setupBindings() {
        viewModel.onWeatherUpdate = { [weak self] weather in
            DispatchQueue.main.async {
                self?.updateUI(with: weather)
                self?.refreshControl.endRefreshing()
                UserDefaults.standard.setValue(weather.name, forKey: "lastCity")
                self?.activityIndicator.stopAnimating()
            }
        }
        
        viewModel.onError = { [weak self] message in
            DispatchQueue.main.async {
                self?.showAlert(message)
                self?.refreshControl.endRefreshing()
                self?.activityIndicator.stopAnimating()
            }
        }
        
    }
        // Actions //
        
        @objc func getWeatherTapped() {
            viewModel.city = cityTextField.text ?? ""
            fetchWeather()
        }
        
        @objc func handleRefresh() {
            fetchWeather()
        }
        
        func fetchWeather() {
            activityIndicator.startAnimating()
            Task {
                await viewModel.fetchWeather()
            }
        }
        
        func updateUI(with data: WeatherResponse) {
            cityLabel.text = data.name
            tempLabel.text = "\(data.main.temp)°C"
            conditionLabel.text = data.weather.first?.description.capitalized
            
            if let icon = data.weather.first?.icon {
                loadImage(icon: icon)
            }
        }
        
        
        
        func loadImage(icon: String) {
            let iconURL = URL(string: "https://openweathermap.org/img/wn/\(icon)@2x.png")!
            Task {
                let (data, _) = try! await URLSession.shared.data(from: iconURL)
                iconImageView.image = UIImage(data: data)
            }
        }
        
        func showAlert(_ message: String) {
            let alert = UIAlertController(title: "Oops!", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .cancel))
            present(alert, animated: true)
        }
        
    
}

