import UIKit

final class StatisticsViewController: UIViewController {
    
    private let levelManager = LevelManager.shared
    private let progressManager = LevelProgressManager.shared
    
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.08, green: 0.08, blue: 0.15, alpha: 1.0)
        
        let titleLabel = UILabel()
        titleLabel.text = "Statistics"
        titleLabel.font = UIFont(name: "AvenirNext-Bold", size: 28)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        let closeButton = UIButton(type: .system)
        closeButton.setTitle("Close", for: .normal)
        closeButton.titleLabel?.font = UIFont(name: "AvenirNext-Medium", size: 17)
        closeButton.setTitleColor(UIColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 1.0), for: .normal)
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(closeButton)
        
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(OverallStatsCell.self, forCellReuseIdentifier: "OverallStatsCell")
        tableView.register(LevelStatisticsCell.self, forCellReuseIdentifier: "LevelStatisticsCell")
        tableView.separatorStyle = .singleLine
        tableView.separatorColor = UIColor(white: 0.3, alpha: 0.5)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            closeButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    @objc private func closeTapped() {
        dismiss(animated: true)
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        .portrait
    }
    
    override var prefersStatusBarHidden: Bool {
        true
    }
}

extension StatisticsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return 1
        }
        return levelManager.getTotalLevelCount()
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if section == 0 {
            return "Overall Progress"
        }
        return "Level Details"
    }
    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        if let header = view as? UITableViewHeaderFooterView {
            header.textLabel?.textColor = UIColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 1.0)
            header.textLabel?.font = UIFont(name: "AvenirNext-DemiBold", size: 14)
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "OverallStatsCell", for: indexPath) as! OverallStatsCell
            let stats = progressManager.getOverallStatistics()
            cell.configure(with: stats)
            return cell
        }
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "LevelStatisticsCell", for: indexPath) as! LevelStatisticsCell
        let levelId = indexPath.row + 1
        
        if let levelData = levelManager.getLevel(levelId),
           let progress = progressManager.getProgress(for: levelId) {
            cell.configure(
                levelData: levelData,
                progress: progress,
                stars: progressManager.getStarRating(for: levelId, levelData: levelData)
            )
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return UITableView.automaticDimension
        }
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 200
        }
        return 90
    }
}

final class OverallStatsCell: UITableViewCell {
    
    private let percentLabel = UILabel()
    private let progressBar = UIProgressView(progressViewStyle: .default)
    private let levelsLabel = UILabel()
    private let starsLabel = UILabel()
    private let attemptsLabel = UILabel()
    private let echosLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = UIColor(red: 0.12, green: 0.12, blue: 0.2, alpha: 1.0)
        selectionStyle = .none
        
        percentLabel.font = UIFont(name: "AvenirNext-Bold", size: 42)
        percentLabel.textColor = UIColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 1.0)
        percentLabel.textAlignment = .center
        percentLabel.translatesAutoresizingMaskIntoConstraints = false
        
        progressBar.progressTintColor = UIColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 1.0)
        progressBar.trackTintColor = UIColor(white: 0.3, alpha: 0.5)
        progressBar.layer.cornerRadius = 4
        progressBar.clipsToBounds = true
        progressBar.translatesAutoresizingMaskIntoConstraints = false
        
        levelsLabel.font = UIFont(name: "AvenirNext-DemiBold", size: 18)
        levelsLabel.textColor = .white
        levelsLabel.textAlignment = .center
        levelsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        starsLabel.font = UIFont(name: "AvenirNext-Medium", size: 15)
        starsLabel.textColor = UIColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1.0)
        starsLabel.textAlignment = .center
        starsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        attemptsLabel.font = UIFont(name: "AvenirNext-Regular", size: 14)
        attemptsLabel.textColor = UIColor(white: 0.7, alpha: 1.0)
        attemptsLabel.textAlignment = .center
        attemptsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        echosLabel.font = UIFont(name: "AvenirNext-Regular", size: 14)
        echosLabel.textColor = UIColor(white: 0.7, alpha: 1.0)
        echosLabel.textAlignment = .center
        echosLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(percentLabel)
        contentView.addSubview(progressBar)
        contentView.addSubview(levelsLabel)
        contentView.addSubview(starsLabel)
        contentView.addSubview(attemptsLabel)
        contentView.addSubview(echosLabel)
        
        NSLayoutConstraint.activate([
            percentLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            percentLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            progressBar.topAnchor.constraint(equalTo: percentLabel.bottomAnchor, constant: 12),
            progressBar.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            progressBar.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            progressBar.heightAnchor.constraint(equalToConstant: 8),
            
            levelsLabel.topAnchor.constraint(equalTo: progressBar.bottomAnchor, constant: 16),
            levelsLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            starsLabel.topAnchor.constraint(equalTo: levelsLabel.bottomAnchor, constant: 8),
            starsLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            attemptsLabel.topAnchor.constraint(equalTo: starsLabel.bottomAnchor, constant: 16),
            attemptsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            
            echosLabel.topAnchor.constraint(equalTo: starsLabel.bottomAnchor, constant: 16),
            echosLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            echosLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    func configure(with stats: OverallStatistics) {
        percentLabel.text = "\(stats.completionPercentage)%"
        progressBar.progress = Float(stats.completionPercentage) / 100.0
        levelsLabel.text = "Levels: \(stats.completedLevels)/\(stats.totalLevels)"
        starsLabel.text = "⭐ \(stats.totalStars)/\(stats.maxStars) Stars"
        attemptsLabel.text = "🎮 \(stats.totalAttempts) Attempts"
        echosLabel.text = "👻 \(stats.totalEchosUsed) Echoes"
    }
}

final class LevelStatisticsCell: UITableViewCell {
    
    private let levelNameLabel = UILabel()
    private let starsLabel = UILabel()
    private let statusLabel = UILabel()
    private let detailsLabel = UILabel()
    private let attemptsLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = UIColor(red: 0.12, green: 0.12, blue: 0.2, alpha: 1.0)
        selectionStyle = .none
        
        levelNameLabel.font = UIFont(name: "AvenirNext-DemiBold", size: 16)
        levelNameLabel.textColor = .white
        levelNameLabel.translatesAutoresizingMaskIntoConstraints = false
        
        starsLabel.font = UIFont.systemFont(ofSize: 14)
        starsLabel.textAlignment = .right
        starsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        statusLabel.font = UIFont(name: "AvenirNext-Medium", size: 13)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        
        detailsLabel.font = UIFont(name: "AvenirNext-Regular", size: 12)
        detailsLabel.textColor = UIColor(white: 0.5, alpha: 1.0)
        detailsLabel.textAlignment = .right
        detailsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        attemptsLabel.font = UIFont(name: "AvenirNext-Regular", size: 12)
        attemptsLabel.textColor = UIColor(white: 0.5, alpha: 1.0)
        attemptsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(levelNameLabel)
        contentView.addSubview(starsLabel)
        contentView.addSubview(statusLabel)
        contentView.addSubview(detailsLabel)
        contentView.addSubview(attemptsLabel)
        
        NSLayoutConstraint.activate([
            levelNameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            levelNameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            levelNameLabel.trailingAnchor.constraint(lessThanOrEqualTo: starsLabel.leadingAnchor, constant: -8),
            
            starsLabel.centerYAnchor.constraint(equalTo: levelNameLabel.centerYAnchor),
            starsLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            starsLabel.widthAnchor.constraint(equalToConstant: 60),
            
            statusLabel.topAnchor.constraint(equalTo: levelNameLabel.bottomAnchor, constant: 6),
            statusLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            detailsLabel.centerYAnchor.constraint(equalTo: statusLabel.centerYAnchor),
            detailsLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            detailsLabel.leadingAnchor.constraint(greaterThanOrEqualTo: statusLabel.trailingAnchor, constant: 8),
            
            attemptsLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 6),
            attemptsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            attemptsLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(levelData: LevelData, progress: LevelProgress, stars: Int) {
        levelNameLabel.text = "Level \(levelData.id): \(levelData.name)"
        
        if !progress.isUnlocked {
            statusLabel.text = "🔒 Locked"
            statusLabel.textColor = UIColor(white: 0.4, alpha: 1.0)
            starsLabel.text = ""
            detailsLabel.text = ""
            attemptsLabel.text = ""
        } else if progress.isCompleted {
            statusLabel.text = "✓ Completed"
            statusLabel.textColor = UIColor(red: 0.3, green: 0.8, blue: 0.4, alpha: 1.0)
            starsLabel.text = String(repeating: "⭐", count: stars) + String(repeating: "☆", count: 3 - stars)
            
            if let bestTime = progress.bestTime {
                let timeString = String(format: "%.1fs", bestTime)
                detailsLabel.text = "Best: \(timeString)"
            } else {
                detailsLabel.text = ""
            }
            
            var attemptsText = "Attempts: \(progress.attempts)"
            if progress.completionCount > 1 {
                attemptsText += " • Completed \(progress.completionCount)x"
            }
            attemptsLabel.text = attemptsText
        } else {
            statusLabel.text = "○ Not completed"
            statusLabel.textColor = UIColor(white: 0.5, alpha: 1.0)
            starsLabel.text = "☆☆☆"
            let target3 = String(format: "%.0fs", levelData.targetTime3Stars)
            detailsLabel.text = "Target: \(target3)"
            attemptsLabel.text = progress.attempts > 0 ? "Attempts: \(progress.attempts)" : "Not started"
        }
    }
}
