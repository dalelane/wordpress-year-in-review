// Main JavaScript for Year In Review

// Utility Functions
function animateNumber(element, target, duration = 2000, suffix = '') {
    const start = 0;
    const increment = target / (duration / 16);
    let current = start;

    const timer = setInterval(() => {
        current += increment;
        if (current >= target) {
            current = target;
            clearInterval(timer);
        }
        element.textContent = Math.floor(current).toLocaleString() + suffix;
    }, 16);
}

function formatNumber(num) {
    return num.toLocaleString();
}

// Intersection Observer for Animations
const observerOptions = {
    threshold: 0.1,
    rootMargin: '0px 0px -100px 0px'
};

const observer = new IntersectionObserver((entries) => {
    entries.forEach(entry => {
        if (entry.isIntersecting) {
            const delay = entry.target.dataset.delay || 0;
            setTimeout(() => {
                entry.target.classList.add('animated');
            }, delay);
            observer.unobserve(entry.target);
        }
    });
}, observerOptions);

// Observe all animated elements
document.addEventListener('DOMContentLoaded', () => {
    document.querySelectorAll('[data-animate]').forEach(el => {
        observer.observe(el);
    });
});

// Chart.js Default Configuration
Chart.defaults.color = '#b3b3b3';
Chart.defaults.font.family = "'Inter', sans-serif";

// Color Palettes
const colorPalette = {
    primary: ['#667eea', '#764ba2', '#f093fb', '#f5576c', '#4facfe', '#00f2fe'],
    warm: ['#fa709a', '#fee140', '#f59e0b', '#ef4444', '#ec4899'],
    cool: ['#06b6d4', '#3b82f6', '#8b5cf6', '#6366f1', '#14b8a6'],
    green: ['#10b981', '#1DB954', '#22c55e', '#84cc16']
};

// 1. OVERVIEW DASHBOARD
function initOverview() {
    // Animate big numbers
    animateNumber(document.getElementById('total-posts'), overviewData.totalPosts);
    animateNumber(document.getElementById('total-words'), overviewData.totalWords);
    animateNumber(document.getElementById('reading-hours'), overviewData.estimatedReadingHours, 2000, ' hrs');

    // Set productive month
    document.getElementById('productive-month').textContent =
        `${overviewData.mostProductiveMonth.monthName} with ${overviewData.mostProductiveMonth.count} posts`;
}

// 2. CALENDAR HEATMAP
function initCalendarHeatmap() {
    const container = document.getElementById('calendar-heatmap');

    // Create a map of dates to counts
    const dateMap = {};
    timelineData.calendarHeatmap.forEach(item => {
        dateMap[item.date] = item.count;
    });

    // Generate all days of 2025
    const startDate = new Date('2025-01-01');
    const endDate = new Date('2025-12-31');

    const monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    for (let d = new Date(startDate); d <= endDate; d.setDate(d.getDate() + 1)) {
        const dateStr = d.toISOString().split('T')[0];
        const count = dateMap[dateStr] || 0;

        // Format date for tooltip
        const month = monthNames[d.getMonth()];
        const dayNum = d.getDate();
        const tooltipText = `${month} ${dayNum}: ${count} post${count !== 1 ? 's' : ''}`;

        const day = document.createElement('div');
        day.className = 'calendar-day';
        day.dataset.count = count;
        day.dataset.tooltip = tooltipText;

        container.appendChild(day);
    }
}

// 3. TIME OF DAY CHART
function initTimeOfDayChart() {
    const ctx = document.getElementById('time-of-day-chart').getContext('2d');

    new Chart(ctx, {
        type: 'doughnut',
        data: {
            labels: timelineData.timeOfDay.map(t => t.period),
            datasets: [{
                data: timelineData.timeOfDay.map(t => t.count),
                backgroundColor: colorPalette.warm,
                borderWidth: 0
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    position: 'bottom'
                }
            }
        }
    });
}

// 4. DAY OF WEEK CHART
function initDayOfWeekChart() {
    const ctx = document.getElementById('day-of-week-chart').getContext('2d');

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: timelineData.dayOfWeek.map(d => d.day),
            datasets: [{
                label: 'Posts',
                data: timelineData.dayOfWeek.map(d => d.count),
                backgroundColor: colorPalette.primary[0],
                borderRadius: 8
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    display: false
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        stepSize: 1
                    }
                }
            }
        }
    });
}

// 5. MONTHLY VOLUME CHART
function initMonthlyVolumeChart() {
    const ctx = document.getElementById('monthly-volume-chart').getContext('2d');

    new Chart(ctx, {
        type: 'line',
        data: {
            labels: timelineData.monthlyVolume.map(m => m.monthName),
            datasets: [{
                label: 'Posts',
                data: timelineData.monthlyVolume.map(m => m.count),
                borderColor: colorPalette.primary[0],
                backgroundColor: colorPalette.primary[0] + '20',
                fill: true,
                tension: 0.4,
                borderWidth: 3,
                pointRadius: 5,
                pointHoverRadius: 7
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    display: false
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        stepSize: 1
                    }
                }
            }
        }
    });
}

// 6. TAG CLOUD
function initTagCloud() {
    const container = document.getElementById('tag-cloud');

    topicsData.topTags.forEach((tag, index) => {
        const tagEl = document.createElement('div');
        tagEl.className = 'tag';
        tagEl.textContent = tag.name;

        // Size based on count
        const fontSize = 0.8 + (tag.count / topicsData.topTags[0].count) * 1.5;
        tagEl.style.fontSize = `${fontSize}rem`;

        container.appendChild(tagEl);
    });
}

// 7. CATEGORIES CHART
function initCategoriesChart() {
    const ctx = document.getElementById('categories-chart').getContext('2d');

    new Chart(ctx, {
        type: 'doughnut',
        data: {
            labels: topicsData.categories.map(c => c.name),
            datasets: [{
                data: topicsData.categories.map(c => c.count),
                backgroundColor: colorPalette.cool,
                borderWidth: 0
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    position: 'bottom'
                }
            }
        }
    });
}

// 8. TOP TAGS CHART
function initTopTagsChart() {
    const ctx = document.getElementById('top-tags-chart').getContext('2d');

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: topicsData.topTags.map(t => t.name),
            datasets: [{
                label: 'Count',
                data: topicsData.topTags.map(t => t.count),
                backgroundColor: colorPalette.primary,
                borderRadius: 8
            }]
        },
        options: {
            indexAxis: 'y',
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    display: false
                }
            },
            scales: {
                x: {
                    beginAtZero: true,
                    ticks: {
                        stepSize: 1
                    }
                }
            }
        }
    });
}

// 9. LENGTH DISTRIBUTION CHART
function initLengthDistributionChart() {
    const ctx = document.getElementById('length-distribution-chart').getContext('2d');

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: contentStatsData.lengthDistribution.map(l => l.category),
            datasets: [{
                label: 'Posts',
                data: contentStatsData.lengthDistribution.map(l => l.count),
                backgroundColor: colorPalette.warm,
                borderRadius: 8
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    display: false
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        stepSize: 1
                    }
                }
            }
        }
    });
}

// 10. READING TIME CHART
function initReadingTimeChart() {
    const ctx = document.getElementById('reading-time-chart').getContext('2d');

    new Chart(ctx, {
        type: 'doughnut',
        data: {
            labels: contentStatsData.readingTimeDistribution.map(r => r.category),
            datasets: [{
                data: contentStatsData.readingTimeDistribution.map(r => r.count),
                backgroundColor: colorPalette.green,
                borderWidth: 0
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    position: 'bottom'
                }
            }
        }
    });
}

// 11. WORDS OVER TIME CHART
function initWordsOverTimeChart() {
    const ctx = document.getElementById('words-over-time-chart').getContext('2d');

    new Chart(ctx, {
        type: 'line',
        data: {
            labels: contentStatsData.wordsOverTime.map(w => w.monthName),
            datasets: [{
                label: 'Avg Words',
                data: contentStatsData.wordsOverTime.map(w => w.avgWords),
                borderColor: colorPalette.primary[2],
                backgroundColor: colorPalette.primary[2] + '20',
                fill: true,
                tension: 0.4,
                borderWidth: 3,
                pointRadius: 5,
                pointHoverRadius: 7
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    display: false
                }
            },
            scales: {
                y: {
                    beginAtZero: true
                }
            }
        }
    });
}

// 12. TITLE LENGTH STATS
function initTitleLengthStats() {
    document.getElementById('avg-title-length').textContent =
        Math.round(contentStatsData.titleLengthStats.average);
    document.getElementById('shortest-title').textContent =
        contentStatsData.titleLengthStats.shortest;
    document.getElementById('longest-title').textContent =
        contentStatsData.titleLengthStats.longest;
}

// 13. MEDIA BREAKDOWN CHART
function initMediaBreakdownChart() {
    const ctx = document.getElementById('media-breakdown-chart').getContext('2d');

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: mediaAnalysisData.mediaBreakdown.map(m => m.type),
            datasets: [{
                label: 'Posts',
                data: mediaAnalysisData.mediaBreakdown.map(m => m.count),
                backgroundColor: colorPalette.cool,
                borderRadius: 8
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    display: false
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        stepSize: 1
                    }
                }
            }
        }
    });
}

// 14. IMAGE DISTRIBUTION CHART
function initImageDistributionChart() {
    const ctx = document.getElementById('image-distribution-chart').getContext('2d');

    new Chart(ctx, {
        type: 'doughnut',
        data: {
            labels: mediaAnalysisData.imageDistribution.map(i => i.category),
            datasets: [{
                data: mediaAnalysisData.imageDistribution.map(i => i.count),
                backgroundColor: colorPalette.primary,
                borderWidth: 0
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    position: 'bottom'
                }
            }
        }
    });
}

// 15. CODE STATS
function initCodeStats() {
    document.getElementById('code-percentage').textContent =
        mediaAnalysisData.codeStats.percentageWithCode.toFixed(1) + '%';
    document.getElementById('posts-with-code').textContent =
        mediaAnalysisData.codeStats.postsWithCode;
    document.getElementById('posts-without-code').textContent =
        mediaAnalysisData.codeStats.postsWithoutCode;
}

// 16. PUNCTUATION CHART
function initPunctuationChart() {
    const ctx = document.getElementById('punctuation-chart').getContext('2d');

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: styleAnalysisData.punctuationPersonality.map(p => p.type),
            datasets: [{
                label: 'Count',
                data: styleAnalysisData.punctuationPersonality.map(p => p.count),
                backgroundColor: colorPalette.warm,
                borderRadius: 8
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    display: false
                }
            },
            scales: {
                y: {
                    beginAtZero: true
                }
            }
        }
    });
}

// 17. FORMATTING CHART
function initFormattingChart() {
    const ctx = document.getElementById('formatting-chart').getContext('2d');

    const formattingData = [
        { label: 'Lists', value: styleAnalysisData.formattingHabits.postsWithLists },
        { label: 'Blockquotes', value: styleAnalysisData.formattingHabits.postsWithBlockquotes },
        { label: 'Headings', value: styleAnalysisData.formattingHabits.postsWithHeadings },
        { label: 'Emphasis', value: styleAnalysisData.formattingHabits.postsWithEmphasis }
    ];

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: formattingData.map(f => f.label),
            datasets: [{
                label: 'Posts',
                data: formattingData.map(f => f.value),
                backgroundColor: colorPalette.cool,
                borderRadius: 8
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    display: false
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        stepSize: 1
                    }
                }
            }
        }
    });
}

// 18. HEADING USAGE CHART
function initHeadingUsageChart() {
    const ctx = document.getElementById('heading-usage-chart').getContext('2d');

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: styleAnalysisData.headingUsage.map(h => h.level),
            datasets: [{
                label: 'Count',
                data: styleAnalysisData.headingUsage.map(h => h.count),
                backgroundColor: colorPalette.green,
                borderRadius: 8
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: {
                    display: false
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        stepSize: 1
                    }
                }
            }
        }
    });
}

// 19. STYLE STATS
function initStyleStats() {
    document.getElementById('avg-links').textContent =
        styleAnalysisData.linkBehavior.avgLinksPerPost.toFixed(1);
    document.getElementById('posts-with-lists').textContent =
        styleAnalysisData.formattingHabits.postsWithLists;
    document.getElementById('posts-with-quotes').textContent =
        styleAnalysisData.formattingHabits.postsWithBlockquotes;
}

// 20. MILESTONES
function initMilestones() {
    // Longest post
    document.getElementById('longest-post-title').textContent =
        contentStatsData.longestPost.title;
    document.getElementById('longest-post-words').textContent =
        formatNumber(contentStatsData.longestPost.words) + ' words';

    // Shortest post
    document.getElementById('shortest-post-title').textContent =
        contentStatsData.shortestPost.title;
    document.getElementById('shortest-post-words').textContent =
        formatNumber(contentStatsData.shortestPost.words) + ' words';

    // Most images
    document.getElementById('most-images-title').textContent =
        mediaAnalysisData.mostImageRichPost.title;
    document.getElementById('most-images-count').textContent =
        Math.floor(mediaAnalysisData.mostImageRichPost.imageCount) + ' images';

    // Most code
    document.getElementById('most-code-title').textContent =
        mediaAnalysisData.mostCodeHeavyPost.title;
    document.getElementById('most-code-count').textContent =
        mediaAnalysisData.mostCodeHeavyPost.codeBlocks + ' code blocks';
}

// 21. EDITING STATS
function initEditingStats() {
    document.getElementById('avg-revisions').textContent =
        editing.revisionStats.avgRevisionsPerPost.toFixed(1);
    document.getElementById('total-revisions').textContent =
        editing.revisionStats.totalRevisions;
    document.getElementById('posts-with-revisions').textContent =
        editing.revisionStats.postsWithRevisions;
}

// 22. MOST EDITED POSTS
function initMostEditedPosts() {
    const container = document.getElementById('edited-posts-list');

    editing.mostEditedPosts.forEach((post, index) => {
        const item = document.createElement('div');
        item.className = 'edited-post-item';
        item.style.animationDelay = `${index * 0.1}s`;

        const title = document.createElement('div');
        title.className = 'edited-post-title';
        title.textContent = post.title;

        const meta = document.createElement('div');
        meta.className = 'edited-post-meta';

        const badge = document.createElement('span');
        badge.className = 'edited-post-badge';
        badge.textContent = `${post.revisionCount} revisions`;

        const published = document.createElement('span');
        published.className = 'edited-post-meta-item';
        published.innerHTML = `📅 Published: ${formatDate(post.date)}`;

        const modified = document.createElement('span');
        modified.className = 'edited-post-meta-item';
        modified.innerHTML = `✏️ Last edited: ${formatDate(post.lastModified)}`;

        meta.appendChild(badge);
        meta.appendChild(published);
        meta.appendChild(modified);

        item.appendChild(title);
        item.appendChild(meta);
        container.appendChild(item);
    });
}

function formatDate(dateStr) {
    const date = new Date(dateStr);
    const options = { year: 'numeric', month: 'short', day: 'numeric' };
    return date.toLocaleDateString('en-US', options);
}

// 23. BONUS STATS
function initBonusStats() {
    animateNumber(document.getElementById('total-characters'), overviewData.totalCharacters);

    document.getElementById('question-titles').textContent =
        styleAnalysisData.titleAnalysis.titlesWithQuestions;

    document.getElementById('common-first-word').textContent =
        styleAnalysisData.titleAnalysis.mostCommonFirstWord;

    animateNumber(document.getElementById('avg-words-per-post'), overviewData.averageWordsPerPost);
}

// Initialize Everything
document.addEventListener('DOMContentLoaded', () => {
    // Overview
    initOverview();

    // Writing Rhythm
    initCalendarHeatmap();
    initTimeOfDayChart();
    initDayOfWeekChart();
    initMonthlyVolumeChart();

    // Topics
    initTagCloud();
    initCategoriesChart();
    initTopTagsChart();

    // Content
    initLengthDistributionChart();
    initReadingTimeChart();
    initWordsOverTimeChart();
    initTitleLengthStats();

    // Media
    initMediaBreakdownChart();
    initImageDistributionChart();
    initCodeStats();

    // Style
    initPunctuationChart();
    initFormattingChart();
    initHeadingUsageChart();
    initStyleStats();

    // Editing
    initEditingStats();
    initMostEditedPosts();

    // Milestones
    initMilestones();

    // Bonus
    initBonusStats();
});
