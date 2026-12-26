// GENERATED FROM assets/FinishX Course Catalogue.xlsx — DO NOT EDIT BY HAND.
import '../../domain/enums/app_enums.dart';
import '../../domain/models/finishx_course.dart';

const List<FinishXCourse> kFinishXCourseCatalogue = [
  FinishXCourse(
    id: 'FX-001',
    title:
        'Data Analyst Bootcamp for Beginners (SQL, Excel, Tableau, Power BI, Python)',
    category: 'Data Analytics & Data Science',
    provider: 'Alex the Analyst (YouTube)',
    shortProvider: 'Alex the Analyst · YouTube',
    duration: '~24 hours (4-6 weeks)',
    shortDuration: '24 hours',
    estimatedWeeks: 6,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free (no cert)',
    bestFor: 'End-to-end 6-week cohort flagship with weekly tool milestones',
    courseUrl: 'https://www.youtube.com/watch?v=PSNXoAs2FtQ',
    thumbnailUrl: 'https://img.youtube.com/vi/PSNXoAs2FtQ/hqdefault.jpg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.youtube,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can write confident SQL queries to filter, group, and join tables',
        topicsCovered:
            'MySQL setup, SELECT, WHERE, GROUP BY, JOINs, CTEs, temp tables',
        progressBoardLabel: 'SQL Foundations',
        discussionPrompt:
            'Which SQL concept felt most intuitive to you this week, and where do you want more practice?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the SQL Data Cleaning & Exploratory Analysis project and upload a screenshot',
        topicsCovered:
            'Data cleaning in SQL, duplicates, window functions, exploratory queries',
        progressBoardLabel: 'SQL Project Done',
        discussionPrompt:
            'What surprised you most about how messy raw data is before analysis begins?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I am now able to create pivot tables, XLOOKUPs, and clean datasets in Excel',
        topicsCovered:
            'Conditional formatting, XLOOKUP, formulas, pivot tables, cleaning, charts',
        progressBoardLabel: 'Excel Mastery',
        discussionPrompt:
            'How could you apply Excel pivot tables or lookups to a dataset you already use?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Finish the Full Beginner Tableau Project and share a dashboard screenshot',
        topicsCovered:
            'Tableau setup, calculated fields, bins, joins, interactive dashboards',
        progressBoardLabel: 'Tableau Dashboard',
        discussionPrompt:
            'What makes a dashboard genuinely easy for a non-technical stakeholder to read?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'I just built my first interactive Power BI report using DAX',
        topicsCovered:
            'Power BI setup, data modeling, DAX basics, report formatting',
        progressBoardLabel: 'Power BI Report',
        discussionPrompt:
            'Comparing Tableau and Power BI, which tool felt more natural to you and why?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Finish the Python/Pandas mini-project and publish your portfolio site',
        topicsCovered:
            'Python basics, Pandas manipulation, GitHub portfolio setup, resume prep',
        progressBoardLabel: 'Portfolio Live',
        discussionPrompt:
            'Looking back over the 6 weeks, which tool are you most excited to specialize in?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-002',
    title: 'Learn SQL Beginner to Advanced in Under 4 Hours',
    category: 'Data Analytics & Data Science',
    provider: 'Alex the Analyst (YouTube)',
    shortProvider: 'Alex the Analyst · YouTube',
    duration: '~4 hours (1-2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free (no cert)',
    bestFor: 'Fast 2-week SQL sprint with peer query reviews',
    courseUrl: 'https://www.youtube.com/watch?v=OT1RErkfLNQ',
    thumbnailUrl: 'https://img.youtube.com/vi/OT1RErkfLNQ/hqdefault.jpg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.youtube,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can write clean SELECT, WHERE, GROUP BY, and JOIN queries from scratch',
        topicsCovered: 'SQL basics, filtering, aggregations, INNER/LEFT JOINs',
        progressBoardLabel: 'SQL Core',
        discussionPrompt:
            'Which JOIN scenario finally clicked for you during this week\'s practice?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can use CTEs, window functions, and stored procedures for advanced analysis',
        topicsCovered:
            'Subqueries, CTEs, window functions, temp tables, string functions',
        progressBoardLabel: 'Advanced SQL',
        discussionPrompt:
            'How do CTEs make complex multi-step queries easier for teammates to read?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-003',
    title: 'Beginner to Pro FREE Excel Data Analysis Course',
    category: 'Data Analytics & Data Science',
    provider: 'Alex the Analyst (YouTube)',
    shortProvider: 'Alex the Analyst · YouTube',
    duration: '~3 hours (1-2 weeks)',
    shortDuration: '3 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free (no cert)',
    bestFor: 'Spreadsheet fundamentals + guided cleaning/pivot project',
    courseUrl: 'https://www.youtube.com/watch?v=v2oNWja7M2E',
    thumbnailUrl: 'https://img.youtube.com/vi/v2oNWja7M2E/hqdefault.jpg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.youtube,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can clean raw spreadsheets and build dynamic pivot tables',
        topicsCovered:
            'Data cleaning, formatting, sorting/filtering, XLOOKUP, pivot tables',
        progressBoardLabel: 'Excel Cleaning',
        discussionPrompt:
            'What is one messy spreadsheet habit you\'re glad to leave behind after this week?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the guided Excel dashboard project and share a screenshot',
        topicsCovered:
            'Pivot charts, slicers, conditional formatting, dashboard layout',
        progressBoardLabel: 'Excel Dashboard',
        discussionPrompt:
            'What story does your Excel dashboard tell in under 10 seconds?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-004',
    title: 'Learn Tableau in Under 2 Hours (+ Mini Project)',
    category: 'Data Analytics & Data Science',
    provider: 'Alex the Analyst (YouTube)',
    shortProvider: 'Alex the Analyst · YouTube',
    duration: '~2 hours (1-2 weeks)',
    shortDuration: '2 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free (no cert)',
    bestFor: 'Quick dashboard-building sprint + peer visual critique',
    courseUrl: 'https://www.youtube.com/watch?v=j8FSP8XuFyk',
    thumbnailUrl: 'https://img.youtube.com/vi/j8FSP8XuFyk/hqdefault.jpg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.youtube,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can connect data, build calculated fields, and create core Tableau charts',
        topicsCovered:
            'Tableau UI, bins, joins/relationships, bar/line/map visualizations',
        progressBoardLabel: 'Tableau Basics',
        discussionPrompt:
            'Which chart type communicated the data pattern most clearly in your practice?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the Tableau Mini Project dashboard and upload a screenshot',
        topicsCovered:
            'Dashboard assembly, filters, formatting, interactive actions',
        progressBoardLabel: 'Tableau Mini Project',
        discussionPrompt:
            'What feedback from a peer would make your dashboard even clearer?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-005',
    title: 'Learn AWS for Analytics in Under 2 Hours',
    category: 'Data Analytics & Data Science',
    provider: 'Alex the Analyst (YouTube)',
    shortProvider: 'Alex the Analyst · YouTube',
    duration: '~2 hours (1-2 weeks)',
    shortDuration: '2 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free (no cert)',
    bestFor: 'Cloud data pipeline exposure (S3, Athena, Glue, QuickSight)',
    courseUrl: 'https://www.youtube.com/watch?v=oHte3qFa-oY',
    thumbnailUrl: 'https://img.youtube.com/vi/oHte3qFa-oY/hqdefault.jpg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.youtube,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can set up S3 buckets and query raw files directly with Amazon Athena',
        topicsCovered:
            'AWS console setup, S3 buckets, Amazon Athena SQL querying',
        progressBoardLabel: 'AWS S3 & Athena',
        discussionPrompt:
            'How does querying files in S3 with Athena compare to using a local database?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can build ETL pipelines with AWS Glue and visualize data in QuickSight',
        topicsCovered: 'AWS Glue, Glue DataBrew, Amazon QuickSight dashboards',
        progressBoardLabel: 'Glue & QuickSight',
        discussionPrompt:
            'When would a cloud analytics pipeline be worth the setup over local Python/Excel?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-006',
    title: 'Data Analytics Essentials',
    category: 'Data Analytics & Data Science',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '30 hours (3-4 weeks)',
    shortDuration: '30 hours',
    estimatedWeeks: 4,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor:
        'Structured Excel, SQL & Tableau cohort with movie dataset portfolio',
    courseUrl:
        'https://www.netacad.com/courses/data-analytics-essentials?courseLang=en-US',
    thumbnailUrl:
        'https://www.netacad.com/p/ff9e491c-49be-4734-803e-a79e6e83dab1/ccd24c0e-1253-4cf7-a5b6-30a04c5731d6/image.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand the end-to-end data analytics lifecycle and data ethics',
        topicsCovered:
            'Data roles, structured vs. unstructured data, lifecycle, privacy',
        progressBoardLabel: 'Analytics Foundations',
        discussionPrompt:
            'What real-world problem in your community could improve with better data tracking?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I am now able to transform, clean, and organize datasets in Excel',
        topicsCovered:
            'Spreadsheet formulas, cleaning, sorting, filtering, summary tables',
        progressBoardLabel: 'Excel Wrangling',
        discussionPrompt:
            'What was the trickiest data quality issue you spotted in this week\'s exercises?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can query relational databases using SQL to answer business questions',
        topicsCovered:
            'Relational DB concepts, SQL SELECT, filtering, aggregations, joins',
        progressBoardLabel: 'SQL Querying',
        discussionPrompt:
            'How did learning SQL change how you think about how apps store data?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Finish the Movies Dataset Portfolio Project in Tableau and earn your badge',
        topicsCovered:
            'Data viz principles, Tableau dashboards, storytelling, portfolio wrap-up',
        progressBoardLabel: 'Portfolio & Badge',
        discussionPrompt:
            'What insight did your movies dataset reveal that wasn\'t obvious from raw rows?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-007',
    title: 'Introduction to Data Science',
    category: 'Data Analytics & Data Science',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '6 hours (1-2 weeks)',
    shortDuration: '6 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Low-friction 2-week intro cohort for career explorers',
    courseUrl: 'https://www.netacad.com/',
    thumbnailUrl:
        'https://netacad.com/sfa-assets/images/png/landingBannerImage.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain what data science is and how organizations collect and use data',
        topicsCovered:
            'Data science lifecycle, data types, collection methods, career roles',
        progressBoardLabel: 'DS Foundations',
        discussionPrompt:
            'Which part of the data science pipeline—collection, analysis, or modeling—excites you most?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Complete the Cisco final quiz and earn your Introduction to Data Science badge',
        topicsCovered:
            'Data ethics, privacy, AI/ML overview, final badge assessment',
        progressBoardLabel: 'DS Intro Badge',
        discussionPrompt:
            'What ethical question should every data team ask before collecting personal data?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-008',
    title: 'Intro to SQL',
    category: 'Data Analytics & Data Science',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~3 hours (1-2 weeks)',
    shortDuration: '3 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor:
        'Interactive BigQuery SQL exercises; ideal for 2-week accountability',
    courseUrl: 'https://www.kaggle.com/learn/intro-to-sql',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can query massive BigQuery datasets using SELECT, WHERE, and GROUP BY',
        topicsCovered:
            'BigQuery workflow, SELECT/FROM/WHERE, GROUP BY, HAVING, COUNT',
        progressBoardLabel: 'BigQuery Basics',
        discussionPrompt:
            'How does querying multi-gigabyte datasets feel different from using a spreadsheet?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish all Intro to SQL Kaggle exercises and earn your free certificate',
        topicsCovered:
            'ORDER BY, AS & WITH (CTEs), joining tables, final exercises',
        progressBoardLabel: 'SQL Cert Earned',
        discussionPrompt:
            'Which SQL clause unlocked the biggest "aha" moment for you this week?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-009',
    title: 'Advanced SQL',
    category: 'Data Analytics & Data Science',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~4 hours (1-2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Follow-up cohort on JOINs, analytic functions & nested queries',
    courseUrl: 'https://www.kaggle.com/learn',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can combine complex datasets with advanced JOINs and UNIONs',
        topicsCovered:
            'INNER, LEFT, RIGHT, FULL JOINs, UNIONs, multi-table patterns',
        progressBoardLabel: 'Advanced JOINs',
        discussionPrompt:
            'What is the most common mistake people make when joining three or more tables?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the Analytic Functions & Nested Data exercises and earn your certificate',
        topicsCovered:
            'Analytic/window functions, nested/repeated fields, query efficiency',
        progressBoardLabel: 'Adv SQL Cert Earned',
        discussionPrompt:
            'How do window functions solve problems that regular GROUP BY queries cannot?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-010',
    title: 'Pandas',
    category: 'Data Analytics & Data Science',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~4 hours (1-2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Hands-on Python DataFrame manipulation milestones',
    courseUrl: 'https://www.kaggle.com/learn',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can create, index, and summarize Python DataFrames with confidence',
        topicsCovered:
            'DataFrames, Series, indexing, selecting, assigning, summary functions',
        progressBoardLabel: 'Pandas Core',
        discussionPrompt:
            'What is one repetitive spreadsheet task you can now automate with Pandas?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone: 'Finish all Pandas exercises and earn your free certificate',
        topicsCovered:
            'Grouping, sorting, data types, missing values, renaming, combining',
        progressBoardLabel: 'Pandas Cert Earned',
        discussionPrompt:
            'When handling missing data, how do you decide whether to drop or fill rows?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-011',
    title: 'Data Visualization',
    category: 'Data Analytics & Data Science',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~4 hours (1-2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Seaborn/Matplotlib chart critiques in peer progress boards',
    courseUrl: 'https://www.kaggle.com/learn',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can build clean line, bar, and scatter plots using Seaborn',
        topicsCovered:
            'Seaborn setup, line charts, bar charts, heatmaps, scatter plots',
        progressBoardLabel: 'Seaborn Charts',
        discussionPrompt:
            'Which chart type is most often misused in presentations, and how would you fix it?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish all distribution/styling exercises and earn your Kaggle certificate',
        topicsCovered:
            'Histograms, KDE plots, custom themes, choosing the right chart',
        progressBoardLabel: 'Data Viz Cert',
        discussionPrompt:
            'What styling tweak made your charts look instantly more readable?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-012',
    title: 'Data Cleaning',
    category: 'Data Analytics & Data Science',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~4 hours (1-2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Practical messy-data workflows & peer troubleshooting',
    courseUrl: 'https://www.kaggle.com/learn',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can handle missing values, scaling, and normalization in messy datasets',
        topicsCovered:
            'Missing values, scaling vs. normalization, parsing dates',
        progressBoardLabel: 'Cleaning Core',
        discussionPrompt:
            'What is the risk of blindly dropping all rows that contain a missing value?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the character encoding & inconsistent data exercises and earn your cert',
        topicsCovered:
            'Character encodings, fuzzy matching, inconsistent text entry cleanup',
        progressBoardLabel: 'Cleaning Cert',
        discussionPrompt:
            'Where have you seen messy text or date formats break a real report?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-013',
    title: 'Geospatial Analysis',
    category: 'Data Analytics & Data Science',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~4 hours (1-2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Interactive mapping projects with high visual shareability',
    courseUrl: 'https://www.kaggle.com/learn',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can load, plot, and manipulate geospatial data with GeoPandas',
        topicsCovered:
            'GeoPandas, coordinate reference systems, interactive Folium maps',
        progressBoardLabel: 'GeoPandas Maps',
        discussionPrompt:
            'What kind of local community or business problem would look clearer on a map?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the proximity analysis exercises and earn your Kaggle certificate',
        topicsCovered:
            'Geocoding, spatial joins, proximity analysis, choropleth maps',
        progressBoardLabel: 'Geospatial Cert',
        discussionPrompt:
            'What surprising pattern did spatial proximity reveal in the course exercises?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-014',
    title: 'Data Analysis with Python',
    category: 'Data Analytics & Data Science',
    provider: 'freeCodeCamp',
    shortProvider: 'freeCodeCamp',
    duration: '~300 hours (6-8 weeks)',
    shortDuration: '300 hours',
    estimatedWeeks: 8,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: '5 portfolio projects (NumPy, Pandas, Matplotlib, Seaborn)',
    courseUrl: 'https://www.freecodecamp.org/learn/data-analysis-with-python',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone: 'I can perform fast numerical array operations using NumPy',
        topicsCovered:
            'Data analysis intro, Jupyter Notebooks, NumPy arrays, indexing, algebra',
        progressBoardLabel: 'NumPy Basics',
        discussionPrompt:
            'Why are NumPy arrays faster and more useful for data work than Python lists?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the Mean-Variance-Standard Deviation Calculator project',
        topicsCovered:
            'Pandas DataFrames, Series, conditional selection, statistical math',
        progressBoardLabel: 'Project 1: Calc',
        discussionPrompt:
            'How did breaking the calculation into dictionary outputs help structure your code?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish the Demographic Data Analyzer project and share your repo link',
        topicsCovered:
            'Data cleaning, duplicates, filtering, aggregating census data',
        progressBoardLabel: 'Project 2: Census',
        discussionPrompt:
            'Which demographic insight stood out to you most, and how did you verify it?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Finish the Medical Data Visualizer project and upload your chart screenshot',
        topicsCovered:
            'Matplotlib, Seaborn heatmaps, categorical plots, normalization',
        progressBoardLabel: 'Project 3: Medical Viz',
        discussionPrompt:
            'What design choices make a medical correlation heatmap clear rather than noisy?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Finish the Page View Time Series Visualizer project and upload a screenshot',
        topicsCovered:
            'Time-series indexing, line plots, bar charts, Seaborn box plots',
        progressBoardLabel: 'Project 4: Time Series',
        discussionPrompt:
            'How does visualizing seasonality with box plots change what you notice?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Finish the Sea Level Predictor project and claim your freeCodeCamp certification',
        topicsCovered:
            'Linear regression with SciPy, forecasting, certification claim',
        progressBoardLabel: 'Project 5 & Cert',
        discussionPrompt:
            'Which of your 5 projects are you proudest to show a future employer?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-015',
    title: 'Data Manipulation and Preparation',
    category: 'Data Analytics & Data Science',
    provider: 'IBM SkillsBuild',
    shortProvider: 'IBM SkillsBuild',
    duration: '3-10 hours (2 weeks)',
    shortDuration: '3-10 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Excel data profiling, cleaning & trend analysis',
    courseUrl: 'https://skillsbuild.org/learning-catalog',
    thumbnailUrl:
        'https://skillsbuild.org/api/social-image/2026/07/CourseCatalog_FB_LinkedIn.v3.jpg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can profile a dataset to spot missing values, duplicates, and anomalies',
        topicsCovered:
            'Data quality analysis, data profiling, identifying errors in datasets',
        progressBoardLabel: 'Data Profiling',
        discussionPrompt:
            'Why is profiling a dataset first better than jumping straight into charts?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the Excel data transformation exercises and earn your IBM badge',
        topicsCovered:
            'Cleaning/transforming data in Excel, trend analysis, badge assessment',
        progressBoardLabel: 'Data Prep Badge',
        discussionPrompt:
            'What single Excel cleaning technique saved you the most manual effort?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-016',
    title: 'Data Visualization and Communication',
    category: 'Data Analytics & Data Science',
    provider: 'IBM SkillsBuild',
    shortProvider: 'IBM SkillsBuild',
    duration: '3-10 hours (2 weeks)',
    shortDuration: '3-10 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Data storytelling + stakeholder presentation discussions',
    courseUrl: 'https://skillsbuild.org/learning-catalog',
    thumbnailUrl:
        'https://skillsbuild.org/api/social-image/2026/07/CourseCatalog_FB_LinkedIn.v3.jpg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can choose the right visual encoding to communicate business insights',
        topicsCovered:
            'Data visualization principles, visual hierarchy, avoiding chart clutter',
        progressBoardLabel: 'Visual Design',
        discussionPrompt:
            'What makes a chart persuasive without distorting the underlying numbers?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the data storytelling presentation exercise and earn your IBM badge',
        topicsCovered:
            'Data storytelling, tailoring insights to stakeholders, badge assessment',
        progressBoardLabel: 'Storytelling Badge',
        discussionPrompt:
            'How do you adapt a data presentation differently for executives vs. analysts?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-017',
    title: 'Manage and Secure Power BI',
    category: 'Data Analytics & Data Science',
    provider: 'Microsoft Learn',
    shortProvider: 'Microsoft Learn',
    duration: '~4-6 hours (2 weeks)',
    shortDuration: '4-6 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Power BI workspaces, semantic models & row-level security',
    courseUrl:
        'https://learn.microsoft.com/en-us/training/paths/manage-secure-power-bi/',
    thumbnailUrl:
        'https://learn.microsoft.com/training/achievements/deploy-and-maintain-data-in-power-bi-social.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can organize Power BI workspaces, semantic models, and distribution methods',
        topicsCovered:
            'Workspaces, semantic models, dashboards vs. reports, distribution',
        progressBoardLabel: 'Power BI Workspaces',
        discussionPrompt:
            'Why is separating semantic models from reports important as a team scales?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can implement Row-Level Security (RLS) and earn my Microsoft Learn badge',
        topicsCovered:
            'Static/dynamic RLS, Object-Level Security (OLS), testing roles',
        progressBoardLabel: 'RLS & Security Badge',
        discussionPrompt:
            'How would you explain Row-Level Security to a manager who just wants a link?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-018',
    title: 'Data Analysis: Visualisations in Excel',
    category: 'Data Analytics & Data Science',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '6 hours (1-2 weeks)',
    shortDuration: '6 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + statement',
    bestFor: 'Quick-win spreadsheet charting & data interpretation',
    courseUrl: 'https://www.open.edu/openlearn/work-skills',
    thumbnailUrl:
        'https://iad.microlink.io/lvMM3uI-PtCqN2KNtaE6tQV6BskaDDjXWRcFSGA9OohKyg8LMP4TyAr90UJP26dEMQlk5Vgen_k6bpkDNgnfkg.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can structure and aggregate raw data into clear Excel summary tables',
        topicsCovered:
            'Qualitative vs. quantitative data, structuring tables, aggregation',
        progressBoardLabel: 'Excel Structuring',
        discussionPrompt:
            'What makes a raw spreadsheet "analysis-ready" versus hard to work with?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the Excel visualization activities and earn your OpenLearn statement',
        topicsCovered:
            'Creating bar/line/scatter charts, interpreting trends, statement',
        progressBoardLabel: 'Excel Viz Statement',
        discussionPrompt:
            'Which chart formatting change improved your graph\'s clarity the most?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-019',
    title: 'Google Data Analytics Professional Certificate',
    category: 'Data Analytics & Data Science',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~6 months (8 weeks/track)',
    shortDuration: '6 months',
    estimatedWeeks: 8,
    level: 'Beginner',
    costTier: 'Paid w/ Financial Aid',
    costDetails: 'Paid w/ financial aid (courses auditable)',
    bestFor: 'Flagship multi-cohort track; run Courses 1-8 as 3-week cohorts',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-data-analytics',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-data-analytics/XDP~SPECIALIZATION!~google-data-analytics.jpeg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.coursera,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand the 6 phases of data analysis (Ask, Prepare, Process, Analyze, Share, Act)',
        topicsCovered:
            'Course 1: Foundations of data, analytical thinking, data roles',
        progressBoardLabel: 'Phase 1: Foundations',
        discussionPrompt:
            'Which phase of the data analysis lifecycle do you think teams rush through most?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can frame SMART business questions and work effectively with spreadsheets',
        topicsCovered:
            'Course 2: Asking effective questions, structured thinking, spreadsheets',
        progressBoardLabel: 'Ask & Spreadsheets',
        discussionPrompt:
            'What makes a stakeholder question "measurable" rather than vague?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can evaluate data integrity, bias, and organize datasets for analysis',
        topicsCovered:
            'Course 3: Data types, metadata, bias, ethical data collection',
        progressBoardLabel: 'Prepare Data',
        discussionPrompt:
            'Where might hidden sampling bias sneak into everyday business surveys?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can clean dirty data using both spreadsheets and SQL queries',
        topicsCovered:
            'Course 4: Data integrity, SQL cleaning, verification, documentation',
        progressBoardLabel: 'Process & Clean',
        discussionPrompt:
            'Why is documenting every cleaning step crucial for reproducibility?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'I can aggregate, join, and calculate insights across tables in SQL',
        topicsCovered:
            'Course 5: SQL aggregations, temporary tables, pivot calculations',
        progressBoardLabel: 'Analyze in SQL',
        discussionPrompt:
            'What calculation or SQL join gave you the clearest insight this week?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Finish a Tableau dashboard and practice presenting data-driven stories',
        topicsCovered:
            'Course 6: Data visualization, Tableau dashboards, presentation skills',
        progressBoardLabel: 'Share & Tableau',
        discussionPrompt:
            'How do you keep a data presentation focused on action instead of just numbers?',
      ),
      CourseWeekBreakdown(
        weekNumber: 7,
        weekLabel: 'Week 7',
        milestone:
            'I can write reproducible R scripts for data cleaning and visualization',
        topicsCovered:
            'Course 7: R programming fundamentals, Tidyverse, ggplot2 visuals',
        progressBoardLabel: 'R Programming',
        discussionPrompt:
            'How does writing analysis in R compare to doing it in Excel or SQL?',
      ),
      CourseWeekBreakdown(
        weekNumber: 8,
        weekLabel: 'Week 8',
        milestone:
            'Complete the Google Data Analytics Capstone Case Study and share your portfolio',
        topicsCovered:
            'Course 8: End-to-end capstone case study, portfolio, interview prep',
        progressBoardLabel: 'Capstone Complete',
        discussionPrompt:
            'What was your favorite finding from your capstone case study?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-020',
    title: 'IBM Data Analyst Professional Certificate',
    category: 'Data Analytics & Data Science',
    provider: 'IBM / Coursera',
    shortProvider: 'Coursera',
    duration: '~4 months (8 weeks/track)',
    shortDuration: '4 months',
    estimatedWeeks: 8,
    level: 'Beginner',
    costTier: 'Paid w/ Financial Aid',
    costDetails: 'Paid w/ financial aid (courses auditable)',
    bestFor:
        'Excel, SQL, Python & Cognos track; great for modular 4-week sprints',
    courseUrl:
        'https://www.coursera.org/professional-certificates/ibm-data-analyst',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~ibm-data-analyst/XDP~SPECIALIZATION!~ibm-data-analyst.jpeg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.coursera,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain the data ecosystem and run core Excel analysis workflows',
        topicsCovered:
            'Courses 1-2: Data roles, Excel basics, data cleaning, pivot tables',
        progressBoardLabel: 'Excel & Ecosystem',
        discussionPrompt:
            'Which Excel feature felt most immediately useful for your daily work?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can build basic interactive dashboards using BI tools like Cognos',
        topicsCovered:
            'Course 3: Data visualization principles, Cognos Analytics dashboards',
        progressBoardLabel: 'BI Dashboards',
        discussionPrompt:
            'What makes an executive KPI dashboard different from an exploratory chart?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can write Python scripts using Pandas, NumPy, and REST APIs',
        topicsCovered:
            'Courses 4-5: Python fundamentals, Pandas, web scraping, APIs',
        progressBoardLabel: 'Python & APIs',
        discussionPrompt:
            'What real-world public data would you love to pull via an API?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can query relational databases using SQL and Python together',
        topicsCovered:
            'Course 6: DDL/DML SQL commands, joins, stored procedures, Python-DB',
        progressBoardLabel: 'SQL & Python',
        discussionPrompt:
            'How does combining SQL with Python unlock workflows neither tool does alone?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'I can build regression models and exploratory data pipelines in Python',
        topicsCovered:
            'Course 7: EDA, correlation, Scikit-learn regression, pipelines',
        progressBoardLabel: 'Data Analysis Py',
        discussionPrompt:
            'How do you check whether a correlation you found is actually meaningful?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone: 'Finish interactive Dash/Plotly visualizations and maps',
        topicsCovered:
            'Course 8: Matplotlib, Seaborn, Folium maps, Plotly Dashboards',
        progressBoardLabel: 'Plotly & Dash',
        discussionPrompt:
            'What interactive filter made your Plotly dashboard most engaging?',
      ),
      CourseWeekBreakdown(
        weekNumber: 7,
        weekLabel: 'Week 7',
        milestone:
            'I understand how to apply Generative AI responsibly in data analytics',
        topicsCovered:
            'Courses 9-10: GenAI case studies in analytics, ethics, career prep',
        progressBoardLabel: 'GenAI in Analytics',
        discussionPrompt:
            'Where can GenAI speed up an analyst\'s workflow without compromising accuracy?',
      ),
      CourseWeekBreakdown(
        weekNumber: 8,
        weekLabel: 'Week 8',
        milestone:
            'Complete the IBM Data Analyst Capstone Project and share your final deck',
        topicsCovered:
            'Course 11: End-to-end capstone data collection, analysis, presentation',
        progressBoardLabel: 'IBM Capstone Done',
        discussionPrompt:
            'What part of the end-to-end capstone stretched your skills the most?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-021',
    title: 'Elements of AI: Introduction to AI',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Univ. of Helsinki / MinnaLearn',
    shortProvider: 'Elements of AI',
    duration: '~30-60 hours (4-6 weeks)',
    shortDuration: '30-60 hours',
    estimatedWeeks: 6,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Non-technical AI literacy + rich ethical/conceptual peer debates',
    courseUrl: 'https://www.elementsofai.com/',
    thumbnailUrl:
        'https://api.microlink.io/?url=https%3A%2F%2Fwww.elementsofai.com%2F&screenshot=true&meta=false&embed=screenshot.url',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can define what AI actually is and separate hype from reality',
        topicsCovered: 'Ch. 1: What is AI, philosophy of AI, ML, robotics',
        progressBoardLabel: 'Ch. 1: What is AI',
        discussionPrompt:
            'Which everyday product surprised you when you learned how little AI it uses?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can model simple real-world problems using search and game trees',
        topicsCovered:
            'Ch. 2: Search and problem solving, state spaces, game trees',
        progressBoardLabel: 'Ch. 2: Problem Solving',
        discussionPrompt:
            'Where in daily life do you see "search and optimization" happening?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I understand how probability and Bayes\' rule help AI handle uncertainty',
        topicsCovered:
            'Ch. 3: Odds, probability, Bayes\' rule, Naive Bayes classification',
        progressBoardLabel: 'Ch. 3: Real-World AI',
        discussionPrompt:
            'How does thinking in probabilities change how you judge AI predictions?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can explain supervised, unsupervised, and nearest-neighbor ML',
        topicsCovered:
            'Ch. 4: Types of ML, nearest-neighbor classifier, regression',
        progressBoardLabel: 'Ch. 4: Machine Learning',
        discussionPrompt:
            'How would you explain supervised vs. unsupervised learning to a friend?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'I understand the core concepts of neural networks and can explain them simply',
        topicsCovered:
            'Ch. 5: Perceptron, weights, activation functions, deep networks',
        progressBoardLabel: 'Ch. 5: Neural Networks',
        discussionPrompt:
            'What part of how neural networks learn felt most fascinating to you?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Finish the final reflection exercises and claim your Elements of AI certificate',
        topicsCovered:
            'Ch. 6: Societal implications, AI ethics, bias, future of work',
        progressBoardLabel: 'Ch. 6 & Cert Earned',
        discussionPrompt:
            'What ethical guardrail should every team deploying AI be required to check?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-022',
    title: 'Building AI (Part II of Elements of AI)',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Univ. of Helsinki / MinnaLearn',
    shortProvider: 'Elements of AI',
    duration: '~50 hours (5-6 weeks)',
    shortDuration: '50 hours',
    estimatedWeeks: 6,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free (paid cert optional)',
    bestFor: 'Multi-tier exercises (no-code to Python) + final AI idea pitch',
    courseUrl: 'https://buildingai.elementsofai.com/',
    thumbnailUrl: 'https://buildingai.elementsofai.com/OG-IMAGE.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can apply optimization and hill-climbing concepts to practical problems',
        topicsCovered: 'Optimization, hill climbing, simulated annealing',
        progressBoardLabel: 'Optimization Basics',
        discussionPrompt:
            'Why is "getting stuck in a local optimum" a useful metaphor for life too?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can use probabilistic reasoning to evaluate uncertain outcomes',
        topicsCovered:
            'Probability exercises, Bayes\' rule in code/logic, Naive Bayes',
        progressBoardLabel: 'Probability Action',
        discussionPrompt:
            'Which probability exercise challenged your intuition the most this week?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can compare linear regression and nearest-neighbor models on real examples',
        topicsCovered: 'Linear regression, overfitting, k-nearest neighbors',
        progressBoardLabel: 'ML Modeling',
        discussionPrompt:
            'How can you tell when a model is memorizing noise instead of real patterns?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I understand how neural networks and NLP techniques process text and patterns',
        topicsCovered:
            'Bag-of-words, TF-IDF, neural net weights, backpropagation concepts',
        progressBoardLabel: 'Neural Nets & NLP',
        discussionPrompt:
            'How does turning words into numbers change what a computer can "understand"?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Finish your personal AI project idea and present it to the cohort',
        topicsCovered:
            'Designing an AI solution, feasibility, community project submission',
        progressBoardLabel: 'AI Idea Pitched',
        discussionPrompt:
            'What peer feedback would make your AI project idea stronger or more realistic?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-023',
    title: 'AI for Everyone',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'DeepLearning.AI / Coursera',
    shortProvider: 'Coursera',
    duration: '7 hours (2 weeks)',
    shortDuration: '7 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor:
        'Non-technical professionals; great for 2-week business AI discussions',
    courseUrl: 'https://www.coursera.org/learn/ai-for-everyone',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~ai-for-everyone/XDP~COURSE!~ai-for-everyone.jpeg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.coursera,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain AI terminology and spot realistic AI opportunities at work',
        topicsCovered:
            'Modules 1-2: What is AI, ML vs. data science, building AI projects',
        progressBoardLabel: 'AI Opportunity',
        discussionPrompt:
            'What task in your organization is a strong candidate for AI—and what isn\'t?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can outline an AI strategy and evaluate ethical risks for a team',
        topicsCovered:
            'Modules 3-4: Building AI in a company, AI strategy, AI & society',
        progressBoardLabel: 'AI Strategy',
        discussionPrompt:
            'What is the biggest cultural barrier to adopting AI responsibly in a team?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-024',
    title: 'Discover the Art of Prompting',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~2 hours (1-2 weeks)',
    shortDuration: '2 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Fast hands-on prompting sprint with live peer prompt-swapping',
    courseUrl:
        'https://www.coursera.org/learn/google-discover-the-art-of-prompting',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~google-discover-the-art-of-prompting/XDP~COURSE!~google-discover-the-art-of-prompting.jpeg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can write clear, specific prompts using key prompting principles',
        topicsCovered:
            'Modules 1-2: LLM output behavior, clear instructions, context, constraints',
        progressBoardLabel: 'Prompt Basics',
        discussionPrompt:
            'What small tweak to a prompt dramatically improved the AI\'s response for you?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can apply few-shot and chain-of-thought prompting to real work tasks',
        topicsCovered:
            'Modules 3-4: Few-shot prompting, iterative refinement, evaluating output',
        progressBoardLabel: 'Prompting Mastery',
        discussionPrompt:
            'Share one prompt template you built this week that saved you real time!',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-025',
    title: 'Prompt Engineering for ChatGPT',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Vanderbilt Univ. / Coursera',
    shortProvider: 'Coursera',
    duration: '~18 hours (2-3 weeks)',
    shortDuration: '18 hours',
    estimatedWeeks: 3,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Deep prompt patterns & real-world workflow automation projects',
    courseUrl: 'https://www.coursera.org/learn/prompt-engineering',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~prompt-engineering/XDP~COURSE!~prompt-engineering.jpeg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can use Persona and Root Prompts to control LLM tone and accuracy',
        topicsCovered:
            'Modules 1-2: Prompt patterns, persona pattern, question refinement',
        progressBoardLabel: 'Core Patterns',
        discussionPrompt:
            'How does giving an AI a specific persona change the depth of its answers?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can build reusable prompt workflows using Few-Shot and Template patterns',
        topicsCovered:
            'Modules 3-4: Few-shot examples, flipped interaction, output templates',
        progressBoardLabel: 'Workflow Patterns',
        discussionPrompt:
            'Which prompt pattern felt most like "programming in plain English"?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish a custom prompt-based mini-app or workflow and share it with peers',
        topicsCovered:
            'Modules 5-6: Cognitive verifier, game/simulation prompts, capstone',
        progressBoardLabel: 'Prompt App Built',
        discussionPrompt:
            'What is the most creative use case you built during this 3-week sprint?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-026',
    title: 'AI Prompting for Everyone',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'DeepLearning.AI / Coursera',
    shortProvider: 'Coursera',
    duration: '8 hours (2 weeks)',
    shortDuration: '8 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Practical research, writing & no-code app building with AI',
    courseUrl: 'https://www.coursera.org/learn/ai-prompting-for-everyone',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~ai-prompting-for-everyone/XDP~COURSE!~ai-prompting-for-everyone.jpeg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can use AI web search and thought-partnership prompts for deeper research',
        topicsCovered:
            'Modules 1-2: Seeking information, deep research, AI thought partnership',
        progressBoardLabel: 'Research & Writing',
        discussionPrompt:
            'How do you push an AI to give honest critique instead of just agreeing?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can generate multimedia and build simple no-code apps with AI',
        topicsCovered:
            'Module 3: Multimodal prompts, image generation, no-code web/app creation',
        progressBoardLabel: 'No-Code AI Build',
        discussionPrompt:
            'What simple tool or page did you build with no code that surprised you?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-027',
    title: 'Introduction to Generative AI',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Google Cloud Skills Boost',
    shortProvider: 'Google Cloud',
    duration: '45 mins (1-2 weeks)',
    shortDuration: '1-2 weeks',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Quick-win GenAI micro-credential + discussion starter',
    courseUrl: 'https://www.cloudskillsboost.google/course_templates/536',
    thumbnailUrl: 'https://www.skills.google/super_G_optimized.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can clearly explain how Generative AI differs from traditional ML',
        topicsCovered:
            'GenAI definition, foundation models, discriminative vs. generative',
        progressBoardLabel: 'GenAI Concepts',
        discussionPrompt:
            'How would you explain traditional vs. Generative AI to a non-tech friend?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Complete the Google Cloud quiz and earn your Introduction to GenAI badge',
        topicsCovered:
            'Prompting basics, GenAI model types, Google Cloud tools, badge quiz',
        progressBoardLabel: 'GenAI Badge Earned',
        discussionPrompt:
            'What is one workflow task you tested with GenAI this week, and how did it go?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-028',
    title: 'Introduction to Large Language Models',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Google Cloud Skills Boost',
    shortProvider: 'Google Cloud',
    duration: '~1 hour (1-2 weeks)',
    shortDuration: '1 hour',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Understanding LLMs & prompt tuning basics in a micro-cohort',
    courseUrl: 'https://www.cloudskillsboost.google/course_templates/539',
    thumbnailUrl: 'https://www.skills.google/super_G_optimized.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand how Large Language Models work and where they shine',
        topicsCovered:
            'LLM architecture overview, pre-training, fine-tuning, use cases',
        progressBoardLabel: 'LLM Foundations',
        discussionPrompt:
            'Which LLM limitation (like hallucinations or context limits) is most important to watch?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Pass the LLM assessment and earn your Google Cloud micro-badge',
        topicsCovered:
            'Prompt tuning, Google GenAI developer tools, badge assessment',
        progressBoardLabel: 'LLM Badge Earned',
        discussionPrompt:
            'How does prompt tuning differ from retraining an entire model from scratch?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-029',
    title: 'Generative AI Leader Certification Path',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Google Cloud Skills Boost',
    shortProvider: 'Google Cloud',
    duration: '~8-12 hours (2-3 weeks)',
    shortDuration: '8-12 hours',
    estimatedWeeks: 3,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free path (exam paid)',
    bestFor: 'Business transformation with Gemini & Google AI Studio',
    courseUrl: 'https://www.cloudskillsboost.google/paths/1951',
    thumbnailUrl: 'https://www.skills.google/super_G_optimized.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand how foundation models create business value across industries',
        topicsCovered:
            'GenAI capabilities, business use cases, Gemini overview',
        progressBoardLabel: 'GenAI Value',
        discussionPrompt:
            'Where could GenAI create measurable value—not just novelty—in your field?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can prototype AI workflows using Gemini, Notebook, and Google AI Studio',
        topicsCovered:
            'Google AI Studio, Gemini Notebook, productivity workflows',
        progressBoardLabel: 'AI Studio Practice',
        discussionPrompt:
            'What was your favorite hands-on experiment inside Google AI Studio?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can design a responsible GenAI adoption roadmap for an organization',
        topicsCovered:
            'Responsible AI governance, change management, exam readiness',
        progressBoardLabel: 'GenAI Leader Ready',
        discussionPrompt:
            'What governance rule would you put in place first before rolling out AI company-wide?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-030',
    title: 'AI Literacy',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'IBM SkillsBuild',
    shortProvider: 'IBM SkillsBuild',
    duration: '3-10 hours (2 weeks)',
    shortDuration: '3-10 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Practical AI use cases + hands-on business challenge',
    courseUrl: 'https://skillsbuild.org/',
    thumbnailUrl:
        'https://skillsbuild.org/api/social-image/2026/07/Home_Linkedin_and_Facebook.jpg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can differentiate between human learning and how AI systems learn',
        topicsCovered:
            'Core AI concepts, human-AI collaboration, industry use cases',
        progressBoardLabel: 'AI Foundations',
        discussionPrompt:
            'Where does human judgment remain irreplaceable even when AI is fast?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the hands-on business challenge and earn your IBM digital credential',
        topicsCovered:
            'Guiding AI assistants, evaluating outputs, business challenge',
        progressBoardLabel: 'AI Credential Earned',
        discussionPrompt:
            'What criteria did you use to judge whether the AI\'s output was trustworthy?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-031',
    title: 'AI Ethics',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'IBM SkillsBuild',
    shortProvider: 'IBM SkillsBuild',
    duration: '1-3 hours (1-2 weeks)',
    shortDuration: '1-3 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor:
        'Case-study discussions on fairness, bias, privacy & explainability',
    courseUrl: 'https://skillsbuild.org/',
    thumbnailUrl:
        'https://skillsbuild.org/api/social-image/2026/07/Home_Linkedin_and_Facebook.jpg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain the 5 pillars of AI ethics (fairness, robustness, explainability, transparency, privacy)',
        topicsCovered:
            'AI bias, human prejudice in data, 5 pillars of trustworthy AI',
        progressBoardLabel: 'AI Ethics Pillars',
        discussionPrompt:
            'Which of the 5 AI ethics pillars is hardest for companies to get right in practice?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Analyze a real-world AI failure case study and earn your IBM SkillsBuild badge',
        topicsCovered:
            'Ethical implementation, privacy safeguards, real-world case studies, badge',
        progressBoardLabel: 'AI Ethics Badge',
        discussionPrompt:
            'What safeguard could have prevented the AI ethics failure you studied this week?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-032',
    title: 'Intro to Machine Learning',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~3 hours (1-2 weeks)',
    shortDuration: '3 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Building first decision tree & random forest models on Kaggle',
    courseUrl: 'https://www.kaggle.com/learn/intro-to-machine-learning',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I just built and validated my first decision tree model in Python',
        topicsCovered:
            'Data exploration, selecting features, DecisionTreeRegressor, MAE',
        progressBoardLabel: 'First ML Model',
        discussionPrompt:
            'How did seeing your first MAE score change how you think about "good enough" predictions?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the Kaggle Housing Prices submission and earn your certificate',
        topicsCovered:
            'Underfitting vs. overfitting, Random Forests, Kaggle competition submission',
        progressBoardLabel: 'Kaggle ML Cert',
        discussionPrompt:
            'What happened to your validation error when you switched to Random Forests?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-033',
    title: 'Intermediate Machine Learning',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~4 hours (1-2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Pipelines, cross-validation, XGBoost & handling missing data',
    courseUrl: 'https://www.kaggle.com/learn/intermediate-machine-learning',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can build clean Scikit-Learn pipelines for missing values and categorical data',
        topicsCovered:
            'Missing values, categorical encoding, Scikit-Learn Pipelines',
        progressBoardLabel: 'ML Pipelines',
        discussionPrompt:
            'Why are pipelines such a lifesaver when moving from an experiment to repeatable code?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the XGBoost & Data Leakage exercises and earn your certificate',
        topicsCovered:
            'Cross-validation, XGBoost gradient boosting, spotting data leakage',
        progressBoardLabel: 'XGBoost & Cert',
        discussionPrompt:
            'Can you think of a real-world scenario where data leakage could ruin a company\'s model?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-034',
    title: 'Feature Engineering',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~5 hours (2 weeks)',
    shortDuration: '5 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Improving model accuracy; great for friendly leaderboard sprints',
    courseUrl: 'https://www.kaggle.com/learn',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can score feature utility using mutual information and create better features',
        topicsCovered:
            'Mutual information, creating interaction features, mathematical transforms',
        progressBoardLabel: 'Feature Utility',
        discussionPrompt:
            'How can domain knowledge help you invent a feature that raw algorithms miss?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the clustering, PCA & target encoding exercises and earn your cert',
        topicsCovered:
            'K-Means clustering features, PCA, target encoding, competition submission',
        progressBoardLabel: 'Feature Eng Cert',
        discussionPrompt:
            'Which feature engineering technique gave your model the biggest accuracy boost?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-035',
    title: 'Intro to Deep Learning',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~4 hours (1-2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Keras/TensorFlow neural networks with guided notebooks',
    courseUrl: 'https://www.kaggle.com/learn',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can build and train a multi-layer neural network in Keras',
        topicsCovered:
            'Single neuron, deep neural networks, stochastic gradient descent, Adam',
        progressBoardLabel: 'Keras Basics',
        discussionPrompt:
            'How did watching the loss curve drop during training help you understand gradient descent?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the overfitting, dropout & binary classification exercises and earn your cert',
        topicsCovered:
            'Early stopping, dropout, batch normalization, binary classification',
        progressBoardLabel: 'Deep Learning Cert',
        discussionPrompt:
            'Why is preventing overfitting even more critical in deep learning than in simple models?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-036',
    title: 'Time Series',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~5 hours (2 weeks)',
    shortDuration: '5 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Real-world forecasting projects for finance/ops learners',
    courseUrl: 'https://www.kaggle.com/learn/time-series',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can model time-series trends and seasonality using regression features',
        topicsCovered:
            'Linear regression with time series, lags, trend, seasonality, Fourier features',
        progressBoardLabel: 'Time Series Core',
        discussionPrompt:
            'What real-world metric in your industry has strong weekly or seasonal patterns?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the hybrid forecasting exercises and earn your Kaggle certificate',
        topicsCovered:
            'Time series as features, hybrid models, multi-step forecasting',
        progressBoardLabel: 'Forecasting Cert',
        discussionPrompt:
            'When might a hybrid model outperform a single forecasting algorithm?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-037',
    title: '5-Day Intensive Generative AI Course',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Kaggle / Google',
    shortProvider: 'Kaggle / Google',
    duration: '~5-10 hours (2 weeks)',
    shortDuration: '5-10 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free (community guide)',
    bestFor: 'Structured 5-day sprint on embeddings, agents & GenAI',
    courseUrl: 'https://www.kaggle.com/learn',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand foundational models, prompt engineering, and embeddings',
        topicsCovered:
            'Days 1-3: Foundational LLMs, prompt engineering, embeddings & vector DBs',
        progressBoardLabel: 'GenAI Embeddings',
        discussionPrompt:
            'How do vector embeddings change the way search works compared to keyword matching?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone: 'Finish the domain-specific LLM & MLOps capstone notebook',
        topicsCovered:
            'Days 4-5: Domain-specific LLMs, GenAI agents, MLOps for GenAI',
        progressBoardLabel: 'GenAI Capstone',
        discussionPrompt:
            'What domain-specific GenAI assistant would be most useful for your team or peers?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-038',
    title: '5-Day AI Agents Intensive Course',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Kaggle / Google',
    shortProvider: 'Kaggle / Google',
    duration: '~5-10 hours (2 weeks)',
    shortDuration: '5-10 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free (community guide)',
    bestFor: 'Hands-on agent architecture & deployment cohort',
    courseUrl: 'https://www.kaggle.com/learn',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can design an AI agent with tool calling, memory, and reasoning loops',
        topicsCovered:
            'Days 1-3: Agent architectures, tools & function calling, context/memory',
        progressBoardLabel: 'Agent Tools',
        discussionPrompt:
            'What is the difference between a single-turn LLM prompt and an autonomous agent?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Build and test a multi-step AI agent prototype in a Kaggle notebook',
        topicsCovered:
            'Days 4-5: Agent evaluation, multi-agent systems, deployment',
        progressBoardLabel: 'Agent Prototype',
        discussionPrompt:
            'Where should a human always stay "in the loop" when deploying AI agents?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-039',
    title: 'AI Security Fundamentals',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Microsoft Learn',
    shortProvider: 'Microsoft Learn',
    duration: '~3-5 hours (2 weeks)',
    shortDuration: '3-5 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Securing AI systems, testing & governance discussions',
    courseUrl:
        'https://learn.microsoft.com/en-us/training/paths/ai-security-fundamentals/',
    thumbnailUrl:
        'https://learn.microsoft.com/training/achievements/generic-trophy-social.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can identify unique threats to AI systems such as prompt injection and data poisoning',
        topicsCovered:
            'AI threat landscape, prompt injection, model inversion, data poisoning',
        progressBoardLabel: 'AI Threats',
        discussionPrompt:
            'Why are traditional web firewalls not enough to stop prompt injection attacks?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Complete the AI security testing & governance path and earn your badge',
        topicsCovered:
            'AI security controls, red-teaming AI, Microsoft security posture',
        progressBoardLabel: 'AI Security Badge',
        discussionPrompt:
            'How can teams test an AI feature for safety before releasing it to users?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-040',
    title: 'CS50\'s Introduction to Artificial Intelligence with Python',
    category: 'Artificial Intelligence, Machine Learning & Generative AI',
    provider: 'Harvard CS50',
    shortProvider: 'Harvard CS50',
    duration: '~10-12 weeks (8 weeks)',
    shortDuration: '10-12 weeks',
    estimatedWeeks: 12,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + CS50 cert',
    bestFor: 'Rigorous search, knowledge, ML & neural net programming projects',
    courseUrl: 'https://cs50.harvard.edu/x/courses/',
    thumbnailUrl: 'https://cs50.harvard.edu/x/2026/assets/sanders.jpg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone: 'Finish the Degrees & Tic-Tac-Toe search projects in Python',
        topicsCovered: 'BFS/DFS, A* search, Minimax, alpha-beta pruning',
        progressBoardLabel: 'Search Projects',
        discussionPrompt:
            'How did implementing Minimax change how you think about strategy games?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the Knights & Minesweeper propositional logic projects',
        topicsCovered: 'Propositional logic, model checking, inference rules',
        progressBoardLabel: 'Logic Projects',
        discussionPrompt:
            'What was the hardest part about translating human logic puzzles into code?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone: 'Finish the PageRank & Heredity probability projects',
        topicsCovered: 'Bayesian networks, Markov models, PageRank algorithm',
        progressBoardLabel: 'Probability Projects',
        discussionPrompt:
            'How does PageRank\'s random-surfer model mirror how people browse the web?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Finish the Crossword constraint-satisfaction optimization project',
        topicsCovered: 'Optimization, hill climbing, simulated annealing, CSPs',
        progressBoardLabel: 'Optimization Project',
        discussionPrompt:
            'Where else in business (like scheduling) do constraint-satisfaction problems show up?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone: 'Finish the Shopping & Nim machine learning and RL projects',
        topicsCovered:
            'Supervised learning, k-NN, Q-learning reinforcement learning',
        progressBoardLabel: 'ML & RL Projects',
        discussionPrompt:
            'How did watching your Nim AI learn from playing against itself feel?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Finish the Traffic neural network image-classification project',
        topicsCovered:
            'Neural networks, CNNs, TensorFlow, image classification',
        progressBoardLabel: 'CNN Traffic Project',
        discussionPrompt:
            'What accuracy surprises did you see when training your traffic-sign classifier?',
      ),
      CourseWeekBreakdown(
        weekNumber: 7,
        weekLabel: 'Week 7',
        milestone: 'Finish the Parser & Attention NLP projects',
        topicsCovered:
            'Context-free grammars, word embeddings, Transformers, attention',
        progressBoardLabel: 'NLP & Attention',
        discussionPrompt:
            'Why was the "attention mechanism" such a turning point for modern LLMs?',
      ),
      CourseWeekBreakdown(
        weekNumber: 8,
        weekLabel: 'Week 8',
        milestone:
            'Review all AI algorithms and claim your free CS50 AI certificate',
        topicsCovered: 'End-to-end AI review, project polish, CS50 certificate',
        progressBoardLabel: 'CS50 AI Cert',
        discussionPrompt:
            'Looking back over these 8 weeks, which AI paradigm excited you the most?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-041',
    title: 'Introduction to Cybersecurity',
    category: 'Cybersecurity',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '6 hours (1-2 weeks)',
    shortDuration: '6 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'High-energy 2-week entry cohort for non-tech & career switchers',
    courseUrl:
        'https://www.netacad.com/courses/introduction-to-cybersecurity?courseLang=en-US',
    thumbnailUrl:
        'https://www.netacad.com/p/ff9e491c-49be-4734-803e-a79e6e83dab1/7dc6e66c-935b-4905-b315-61b12ecb801a/image.png',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.other,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can identify common cyber threats, social engineering tactics, and vulnerabilities',
        topicsCovered:
            'Cyber threat landscape, malware, phishing, personal digital safety',
        progressBoardLabel: 'Threat Awareness',
        discussionPrompt:
            'Which common cyberattack technique surprised you because of how simple it is?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Pass the Cisco final exam and earn your Introduction to Cybersecurity badge',
        topicsCovered:
            'Organizational defense, CIA triad, career pathways, final exam',
        progressBoardLabel: 'Cyber Intro Badge',
        discussionPrompt:
            'Which cybersecurity role (defense, forensics, or governance) appeals to you most?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-042',
    title: 'Cyber Threat Management',
    category: 'Cybersecurity',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '16 hours (3 weeks)',
    shortDuration: '16 hours',
    estimatedWeeks: 3,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Risk assessment, incident response & governance discussions',
    courseUrl: 'https://www.netacad.com/',
    thumbnailUrl:
        'https://netacad.com/sfa-assets/images/png/landingBannerImage.png',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can assess organizational assets and prioritize security risks',
        topicsCovered:
            'Governance, compliance, risk management frameworks, vulnerability scanning',
        progressBoardLabel: 'Risk Assessment',
        discussionPrompt:
            'Why can\'t an organization fix everything at once, and how should teams prioritize?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can outline an effective incident response and disaster recovery plan',
        topicsCovered:
            'Security controls, endpoint/network defense, incident response lifecycles',
        progressBoardLabel: 'Incident Response',
        discussionPrompt:
            'What is the biggest human bottleneck during a live security incident?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Pass the Cyber Threat Management assessment and earn your Cisco badge',
        topicsCovered:
            'Forensics basics, business continuity, threat intelligence, badge exam',
        progressBoardLabel: 'Threat Mgmt Badge',
        discussionPrompt:
            'How has this course changed the way you read cybersecurity news headlines?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-043',
    title: 'Ethical Hacker',
    category: 'Cybersecurity',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '70 hours (8 weeks)',
    shortDuration: '70 hours',
    estimatedWeeks: 8,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Gamified offensive security narrative with 34 hands-on labs',
    courseUrl:
        'https://www.netacad.com/courses/ethical-hacker?courseLang=en-US',
    thumbnailUrl:
        'https://www.netacad.com/p/ff9e491c-49be-4734-803e-a79e6e83dab1/fc550241-ee17-45d1-87dd-1046b6aeb89a/image.png',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can scope an ethical hacking engagement legally and ethically',
        topicsCovered:
            'Rules of engagement, legal frameworks, pentest lifecycle, recon',
        progressBoardLabel: 'Recon & Ethics',
        discussionPrompt:
            'Why is written authorization the most critical step before running a single scan?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the network scanning & enumeration labs and share a key takeaway',
        topicsCovered:
            'Footprinting, Nmap scanning, service enumeration, social engineering',
        progressBoardLabel: 'Scanning Labs',
        discussionPrompt:
            'What can an attacker learn from public OSINT before touching a target network?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can identify and document common network and wireless vulnerabilities',
        topicsCovered:
            'Vulnerability scanning, wireless threats, network exploitation concepts',
        progressBoardLabel: 'Network Vulns',
        discussionPrompt:
            'What is the difference between finding a bug and proving its business impact?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Finish the web application exploitation labs and upload a screenshot',
        topicsCovered:
            'OWASP Top 10, SQL injection, XSS, application-layer weaknesses',
        progressBoardLabel: 'App Exploitation',
        discussionPrompt:
            'Which OWASP vulnerability feels most preventable if developers catch it early?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone: 'I can analyze IoT and cloud security attack surfaces',
        topicsCovered:
            'IoT device risks, cloud misconfigurations, privilege escalation basics',
        progressBoardLabel: 'IoT & Cloud Risks',
        discussionPrompt:
            'Why do IoT devices often become the weakest link in an otherwise secure network?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Finish the post-exploitation and lateral movement lab exercises',
        topicsCovered:
            'Maintaining access, pivoting, log analysis, detection evasion concepts',
        progressBoardLabel: 'Post-Exploitation',
        discussionPrompt:
            'How does thinking like an attacker make you a stronger defender?',
      ),
      CourseWeekBreakdown(
        weekNumber: 7,
        weekLabel: 'Week 7',
        milestone:
            'Write a structured vulnerability assessment report with mitigations',
        topicsCovered:
            'Pentest reporting, severity scoring, remediation communication',
        progressBoardLabel: 'Pentest Reporting',
        discussionPrompt:
            'How do you translate technical exploit details into clear actions for leaders?',
      ),
      CourseWeekBreakdown(
        weekNumber: 8,
        weekLabel: 'Week 8',
        milestone:
            'Pass the Ethical Hacker final exam and earn your Cisco digital badge',
        topicsCovered:
            'Review of 34 labs, offensive-to-defensive mapping, final exam',
        progressBoardLabel: 'Ethical Hacker Badge',
        discussionPrompt:
            'Looking back across 8 weeks, what was your biggest technical breakthrough?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-044',
    title: 'Networking Basics',
    category: 'Cybersecurity',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '22 hours (4 weeks)',
    shortDuration: '22 hours',
    estimatedWeeks: 4,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor:
        'Essential TCP/IP, routing & Packet Tracer foundation for security',
    courseUrl: 'https://www.netacad.com/',
    thumbnailUrl:
        'https://netacad.com/sfa-assets/images/png/landingBannerImage.png',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain how data travels across networks using IP addresses and OSI layers',
        topicsCovered:
            'Network types, OSI/TCP-IP models, IPv4 addressing, media types',
        progressBoardLabel: 'Network Models',
        discussionPrompt:
            'What analogy helps you remember IP addresses vs. MAC addresses?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish your first Packet Tracer simulation connecting devices on a LAN',
        topicsCovered:
            'Ethernet switching, ARP, routers, Cisco Packet Tracer labs',
        progressBoardLabel: 'Packet Tracer Lab',
        discussionPrompt:
            'What clicked for you once you watched packets move inside Packet Tracer?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can configure basic wireless networks and troubleshoot DNS/DHCP issues',
        topicsCovered:
            'IPv6 basics, DHCP, DNS, wireless standards, small-office routing',
        progressBoardLabel: 'DNS, DHCP & Wi-Fi',
        discussionPrompt:
            'Next time your Wi-Fi drops, what troubleshooting steps will you check first?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Pass the Networking Basics final exam and earn your Cisco digital badge',
        topicsCovered:
            'Transport layer (TCP/UDP), common ports, troubleshooting, final exam',
        progressBoardLabel: 'Networking Badge',
        discussionPrompt:
            'How does understanding networking give you an edge in cloud or cybersecurity?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-045',
    title: 'Getting Started with Cisco Packet Tracer',
    category: 'Cybersecurity',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '2 hours (1 week)',
    shortDuration: '2 hours',
    estimatedWeeks: 1,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Quick lab-setup pre-course before networking/security cohorts',
    courseUrl: 'https://www.netacad.com/',
    thumbnailUrl:
        'https://netacad.com/sfa-assets/images/png/landingBannerImage.png',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'Install Packet Tracer, build a 2-device network, and earn your badge',
        topicsCovered:
            'Packet Tracer UI, cabling, physical vs. logical workspace, basic ping',
        progressBoardLabel: 'Packet Tracer Ready',
        discussionPrompt:
            'How does simulating a network visually make abstract concepts easier to grasp?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-046',
    title: 'Cybersecurity Essentials',
    category: 'Cybersecurity',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '70 hours (6-8 weeks)',
    shortDuration: '70 hours',
    estimatedWeeks: 8,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free (self-paced varies)',
    bestFor: 'Comprehensive security controls & defense fundamentals',
    courseUrl: 'https://www.netacad.com/',
    thumbnailUrl:
        'https://netacad.com/sfa-assets/images/png/landingBannerImage.png',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.other,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain the CIA triad, security controls, and common attack types',
        topicsCovered:
            'Cybersecurity principles, CIA triad, malware, social engineering',
        progressBoardLabel: 'Cyber Principles',
        discussionPrompt:
            'Where do you see trade-offs between strict security and user convenience?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can apply cryptography basics and hashing to protect data integrity',
        topicsCovered:
            'Symmetric/asymmetric encryption, hashing, PKI, digital signatures',
        progressBoardLabel: 'Cryptography Basics',
        discussionPrompt:
            'Why is hashing used for passwords instead of reversible encryption?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can configure basic access control, authentication, and network defenses',
        topicsCovered: 'AAA, MFA, firewalls, IDS/IPS, VPNs',
        progressBoardLabel: 'Access & Defense',
        discussionPrompt:
            'What is the strongest argument for turning on MFA across every personal account?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can harden endpoints, operating systems, and wireless networks',
        topicsCovered:
            'OS hardening, endpoint security, wireless encryption, patch management',
        progressBoardLabel: 'Endpoint Hardening',
        discussionPrompt:
            'Which simple OS hardening step gives the highest security return for minimal effort?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'I can analyze security logs to detect suspicious network activity',
        topicsCovered:
            'Log monitoring, SIEM concepts, anomaly detection, threat hunting',
        progressBoardLabel: 'Log Analysis',
        discussionPrompt:
            'What kind of log pattern would immediately make you suspect a brute-force attempt?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone: 'Complete the final Cybersecurity Essentials assessment',
        topicsCovered:
            'Incident response, security policies, ethics, comprehensive review',
        progressBoardLabel: 'Cyber Essentials Done',
        discussionPrompt:
            'Which defensive layer do you feel most confident implementing after this course?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-047',
    title: 'Foundations of Cybersecurity (Google Cert Course 1)',
    category: 'Cybersecurity',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '10 hours (2 weeks)',
    shortDuration: '10 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Core security ethics, SIEM intro & career pathway exploration',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-cybersecurity',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-cybersecurity/XDP~SPECIALIZATION!~google-cybersecurity.jpeg',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.coursera,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain the 8 CISSP security domains and entry-level analyst duties',
        topicsCovered:
            'Cybersecurity careers, historical attacks, CISSP 8 domains',
        progressBoardLabel: 'Security Domains',
        discussionPrompt:
            'Which of the 8 security domains aligns best with your existing strengths?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can apply core ethics and identify common SIEM and playbook tools',
        topicsCovered:
            'NIST CSF, security ethics, SIEM tools, network protocol analyzers',
        progressBoardLabel: 'SIEM & Frameworks',
        discussionPrompt:
            'Why is ethical integrity non-negotiable for anyone holding security access?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-048',
    title: 'Play It Safe: Manage Security Risks (Course 2)',
    category: 'Cybersecurity',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '9 hours (2 weeks)',
    shortDuration: '9 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Security frameworks (NIST), audits & threat playbooks',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-cybersecurity',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-cybersecurity/XDP~SPECIALIZATION!~google-cybersecurity.jpeg',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can conduct a basic security audit using the NIST Cybersecurity Framework',
        topicsCovered:
            'Security threats, NIST CSF, risk management, compliance basics',
        progressBoardLabel: 'NIST & Risk',
        discussionPrompt:
            'How does a standardized framework help teams communicate about security risks?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Draft an incident escalation playbook and review SIEM alert scenarios',
        topicsCovered: 'Security audits, SIEM dashboards, incident playbooks',
        progressBoardLabel: 'Security Playbook',
        discussionPrompt:
            'What makes an incident playbook calm and actionable during a real emergency?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-049',
    title: 'Connect and Protect: Networks & Network Security (Course 3)',
    category: 'Cybersecurity',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '12 hours (2-3 weeks)',
    shortDuration: '12 hours',
    estimatedWeeks: 3,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Firewalls, VPNs & network hardening discussions',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-cybersecurity',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-cybersecurity/XDP~SPECIALIZATION!~google-cybersecurity.jpeg',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain TCP/IP, network topologies, and packet encapsulation',
        topicsCovered:
            'Network architecture, TCP/IP model, DNS, HTTP, cloud networks',
        progressBoardLabel: 'Network Core',
        discussionPrompt:
            'What happens behind the scenes in the 200ms after you type a URL?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can identify network attacks (DoS, spoofing) and recommend hardening steps',
        topicsCovered: 'Firewalls, VPNs, DoS/DDoS, spoofing, network hardening',
        progressBoardLabel: 'Network Hardening',
        discussionPrompt:
            'Why is network segmentation so effective at limiting the blast radius of a breach?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-050',
    title: 'Tools of the Trade: Linux and SQL (Course 4)',
    category: 'Cybersecurity',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '23 hours (3-4 weeks)',
    shortDuration: '23 hours',
    estimatedWeeks: 4,
    level: 'Beginner-Int.',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Hands-on command-line & SQL filtering sprints',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-cybersecurity',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-cybersecurity/XDP~SPECIALIZATION!~google-cybersecurity.jpeg',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can navigate Linux file systems and manage user permissions via CLI',
        topicsCovered:
            'OS architecture, Bash shell, Linux directories, `chmod` permissions',
        progressBoardLabel: 'Linux CLI',
        discussionPrompt:
            'What felt intimidating about the command line at first that now feels natural?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can query security event logs using SQL filters and joins',
        topicsCovered:
            'Relational databases, SQL `SELECT`, `WHERE`, `AND/OR/NOT`, `JOIN`',
        progressBoardLabel: 'SQL for Security',
        discussionPrompt:
            'How can SQL help a SOC analyst spot suspicious login patterns faster?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-051',
    title: 'Automate Cybersecurity Tasks with Python (Course 7)',
    category: 'Cybersecurity',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '25 hours (4 weeks)',
    shortDuration: '25 hours',
    estimatedWeeks: 4,
    level: 'Intermediate',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Practical Python log-parsing & automation portfolio pieces',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-cybersecurity',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-cybersecurity/XDP~SPECIALIZATION!~google-cybersecurity.jpeg',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can write Python loops, functions, and string parsing for security tasks',
        topicsCovered:
            'Python fundamentals, conditionals, loops, functions, string/list parsing',
        progressBoardLabel: 'Python Security Core',
        discussionPrompt:
            'What manual security check could you imagine scripting with Python?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the IP allow-list file-parsing script and share your logic',
        topicsCovered:
            'File I/O in Python, regex for logs, debugging, IP allow-list automation',
        progressBoardLabel: 'Allow-List Script',
        discussionPrompt:
            'Why is automating repetitive log checks both faster and less error-prone than manual review?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-052',
    title: 'IBM Cybersecurity Analyst Professional Certificate',
    category: 'Cybersecurity',
    provider: 'IBM / Coursera',
    shortProvider: 'Coursera',
    duration: '~4 months (8 weeks/track)',
    shortDuration: '4 months',
    estimatedWeeks: 8,
    level: 'Beginner-Int.',
    costTier: 'Paid w/ Financial Aid',
    costDetails: 'Paid w/ financial aid (courses auditable)',
    bestFor:
        'Modular 14-course track (OS, PenTesting, Forensics, CompTIA prep)',
    courseUrl:
        'https://www.coursera.org/professional-certificates/ibm-cybersecurity-analyst',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~ibm-cybersecurity-analyst/XDP~SPECIALIZATION!~ibm-cybersecurity-analyst.jpeg',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand cybersecurity careers, essential terminology, and attack vectors',
        topicsCovered:
            'Courses 1-2: Cybersecurity careers, essentials, CIA triad, governance',
        progressBoardLabel: 'Cyber Foundations',
        discussionPrompt:
            'What motivated you to explore cybersecurity as a career or skill track?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can classify malware, phishing, and common cybersecurity tools',
        topicsCovered:
            'Course 3: Cyberattacks, threat actors, SIEM & security tool overview',
        progressBoardLabel: 'Threats & Tools',
        discussionPrompt:
            'Which social engineering tactic do you think is hardest for employees to spot?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can administer basic security controls across Windows and Linux OS',
        topicsCovered:
            'Course 4: OS overview, Windows/Linux admin, permissions, hardening',
        progressBoardLabel: 'OS Security',
        discussionPrompt:
            'Why do most enterprise security incidents involve OS misconfigurations?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can analyze network traffic and identify database vulnerabilities',
        topicsCovered:
            'Courses 5-6: Network security, packet analysis, SQLi & DB security',
        progressBoardLabel: 'Network & DB Sec',
        discussionPrompt:
            'How does parameterized querying completely neutralize SQL injection?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'I can map security architecture and compliance standards (GDPR, HIPAA, ISO)',
        topicsCovered:
            'Courses 7-8: Security architecture, IAM, compliance frameworks',
        progressBoardLabel: 'Arch & Compliance',
        discussionPrompt:
            'Why do compliance standards act as a floor rather than a ceiling for security?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'I understand penetration testing, threat hunting, and cryptography basics',
        topicsCovered:
            'Course 9: Pentesting methodology, threat hunting, encryption/PKI',
        progressBoardLabel: 'Pentest & Crypto',
        discussionPrompt:
            'How do threat hunters proactively look for attackers before alerts fire?',
      ),
      CourseWeekBreakdown(
        weekNumber: 7,
        weekLabel: 'Week 7',
        milestone:
            'I can outline incident response steps and digital forensics preservation',
        topicsCovered:
            'Course 10: Incident response phases, evidence handling, forensics',
        progressBoardLabel: 'Forensics & IR',
        discussionPrompt:
            'Why is preserving volatile memory/logs so critical during early incident response?',
      ),
      CourseWeekBreakdown(
        weekNumber: 8,
        weekLabel: 'Week 8',
        milestone:
            'Complete the IBM Cybersecurity Capstone case studies and Security+ prep',
        topicsCovered:
            'Courses 11-14: Case studies, capstone, Security+ prep, GenAI in cyber',
        progressBoardLabel: 'IBM Cyber Capstone',
        discussionPrompt:
            'Which real-world breach case study taught you the biggest lesson?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-053',
    title: 'Introduction to Security, Compliance, and Identity (SC-900)',
    category: 'Cybersecurity',
    provider: 'Microsoft Learn',
    shortProvider: 'Microsoft Learn',
    duration: '~3-5 hours (2 weeks)',
    shortDuration: '3-5 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Cloud identity, Zero Trust & compliance fundamentals',
    courseUrl:
        'https://learn.microsoft.com/en-us/training/paths/describe-concepts-of-security-compliance-identity/',
    thumbnailUrl:
        'https://learn.microsoft.com/training/achievements/describe-the-concepts-of-security-compliance-and-identity-social.png',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain Zero Trust principles and the shared responsibility model',
        topicsCovered:
            'Zero Trust, defense-in-depth, shared responsibility, encryption',
        progressBoardLabel: 'Zero Trust Basics',
        discussionPrompt:
            'Why has "never trust, always verify" replaced traditional perimeter security?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Complete the SC-900 concepts path and earn your Microsoft Learn trophy',
        topicsCovered:
            'Identity as perimeter, authentication vs. authorization, compliance',
        progressBoardLabel: 'SC-900 Badge Earned',
        discussionPrompt:
            'How does managing identity differ from just putting up a network firewall?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-054',
    title: 'Implement Security for AI',
    category: 'Cybersecurity',
    provider: 'Microsoft Learn',
    shortProvider: 'Microsoft Learn',
    duration: '~4-6 hours (2 weeks)',
    shortDuration: '4-6 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Securing Copilot/AI workflows with Microsoft Purview & Defender',
    courseUrl:
        'https://learn.microsoft.com/en-us/training/paths/implement-ai-security/',
    thumbnailUrl:
        'https://learn.microsoft.com/training/achievements/generic-trophy-social.png',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can map how sensitive data flows through AI tools and spot overexposure',
        topicsCovered:
            'Microsoft Purview DSPM for AI, SharePoint exposure, Copilot risks',
        progressBoardLabel: 'AI Data Posture',
        discussionPrompt:
            'What sensitive company data would you worry about leaking into an internal AI tool?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can configure security controls for AI apps and earn my Microsoft badge',
        topicsCovered:
            'Defender for Cloud Apps, Entra ID, mitigating AI interaction risks',
        progressBoardLabel: 'AI Sec Badge Earned',
        discussionPrompt:
            'How can teams enable AI productivity without losing control of confidential data?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-055',
    title: 'Introduction to Cyber Security: Stay Safe Online',
    category: 'Cybersecurity',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '24 hours (3-4 weeks)',
    shortDuration: '24 hours',
    estimatedWeeks: 4,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Practical personal & workplace cyber hygiene',
    courseUrl: 'https://www.open.edu/openlearn/work-skills',
    thumbnailUrl:
        'https://iad.microlink.io/lvMM3uI-PtCqN2KNtaE6tQV6BskaDDjXWRcFSGA9OohKyg8LMP4TyAr90UJP26dEMQlk5Vgen_k6bpkDNgnfkg.png',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can spot phishing, malware, and identity-theft risks in daily life',
        topicsCovered:
            'Threat landscape, malware types, phishing, password hygiene',
        progressBoardLabel: 'Online Safety',
        discussionPrompt:
            'What is one personal security habit you upgraded immediately after Week 1?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I understand network security, cryptography, and firewall basics',
        topicsCovered:
            'Home/work networks, encryption, firewalls, access control',
        progressBoardLabel: 'Network Safety',
        discussionPrompt:
            'How would you explain HTTPS encryption to a non-technical family member?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Complete the risk-management activities and earn your OpenLearn badge',
        topicsCovered:
            'Risk management, legal frameworks, recovery, digital badge quiz',
        progressBoardLabel: 'Cyber Safe Badge',
        discussionPrompt:
            'What is your personal "backup and recovery" plan if a device is lost or compromised?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-056',
    title: 'CS50\'s Introduction to Cybersecurity',
    category: 'Cybersecurity',
    provider: 'Harvard CS50',
    shortProvider: 'Harvard CS50',
    duration: '~5 weeks (5 weeks)',
    shortDuration: '5 weeks',
    estimatedWeeks: 5,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + CS50 cert',
    bestFor:
        'Accessible, real-world breakdown of authentication, encryption & attacks',
    courseUrl: 'https://cs50.harvard.edu/x/courses/',
    thumbnailUrl: 'https://cs50.harvard.edu/x/2026/assets/sanders.jpg',
    journeyCategory: JourneyCategory.cybersecurity,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can secure accounts against brute-force, phishing, and credential stuffing',
        topicsCovered: 'Passwords, 2FA/MFA, passkeys, social engineering',
        progressBoardLabel: 'Securing Accounts',
        discussionPrompt:
            'Why are passkeys and hardware keys a major step forward from SMS 2FA?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I understand how symmetric/asymmetric encryption and hashing protect data',
        topicsCovered:
            'Secret-key vs. public-key cryptography, hashing, salting',
        progressBoardLabel: 'Securing Data',
        discussionPrompt:
            'How does public-key cryptography let two strangers communicate privately?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can explain how HTTPS, VPNs, and firewalls protect data in transit',
        topicsCovered: 'TLS/HTTPS, certificates, firewalls, proxies, VPNs',
        progressBoardLabel: 'Securing Systems',
        discussionPrompt:
            'What happens when a browser warns you about an invalid SSL certificate?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can spot common software vulnerabilities like buffer overflows and XSS',
        topicsCovered: 'Memory safety, SQLi, XSS, CSRF, supply-chain risks',
        progressBoardLabel: 'Securing Software',
        discussionPrompt:
            'Why is validating user input on the server side always mandatory?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Complete the final cybersecurity assessment and claim your CS50 certificate',
        topicsCovered:
            'Threat modeling, risk trade-offs, final reflection, CS50 certificate',
        progressBoardLabel: 'CS50 Cyber Cert',
        discussionPrompt:
            'What is the single most valuable mindset shift you gained from CS50 Cybersecurity?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-057',
    title: 'Foundations of User Experience (UX) Design',
    category: 'UX Design & Product Design',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~12 hours (2-3 weeks)',
    shortDuration: '12 hours',
    estimatedWeeks: 3,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Design sprints, equity-focused design & portfolio kickoff',
    courseUrl:
        'https://www.coursera.org/learn/foundations-user-experience-design',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~foundations-user-experience-design/XDP~COURSE!~foundations-user-experience-design.jpeg',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.coursera,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain the UX design process, accessibility, and equity-focused design',
        topicsCovered:
            'What is UX, entry-level roles, universal & equity-focused design',
        progressBoardLabel: 'UX Foundations',
        discussionPrompt:
            'What everyday physical or digital product has noticeably great—or terrible—UX?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can plan a design sprint and outline my first UX portfolio project',
        topicsCovered:
            'Design sprints, UX research methods, bias in research, portfolio setup',
        progressBoardLabel: 'Design Sprints',
        discussionPrompt:
            'How does a 5-day design sprint help teams avoid building the wrong product?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-058',
    title: 'Start the UX Design Process: Empathize, Define, and Ideate',
    category: 'UX Design & Product Design',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~20-25 hours (3-4 weeks)',
    shortDuration: '20-25 hours',
    estimatedWeeks: 4,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Peer persona critiques, user pain-point mapping & ideation',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-ux-design',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-ux-design/XDP~SPECIALIZATION!~google-ux-design.jpeg',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can conduct user interviews and create empathy maps and personas',
        topicsCovered:
            'Empathizing with users, user interviews, empathy maps, personas',
        progressBoardLabel: 'User Empathy',
        discussionPrompt:
            'What surprised you most when stepping into a user\'s shoes instead of your own?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can write clear user stories, problem statements, and value propositions',
        topicsCovered:
            'User stories, user journey maps, problem statements, hypothesis statements',
        progressBoardLabel: 'Define Problem',
        discussionPrompt:
            'Why is defining the right problem half the battle in product design?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish Crazy Eights sketches and competitive audits for your portfolio project',
        topicsCovered:
            'Competitive audits, How Might We questions, Crazy Eights ideation',
        progressBoardLabel: 'Ideation Sketches',
        discussionPrompt:
            'How did forcing yourself to sketch 8 ideas in 8 minutes unlock new concepts?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-059',
    title: 'Build Wireframes and Low-Fidelity Prototypes',
    category: 'UX Design & Product Design',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~18-22 hours (3 weeks)',
    shortDuration: '18-22 hours',
    estimatedWeeks: 3,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Weekly paper/digital wireframe show-and-tell in cohort chat',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-ux-design',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-ux-design/XDP~SPECIALIZATION!~google-ux-design.jpeg',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can sketch storyboards and paper wireframes for core user flows',
        topicsCovered:
            'Goal statements, user flows, big-picture vs. close-up storyboards, paper wireframes',
        progressBoardLabel: 'Paper Wireframes',
        discussionPrompt:
            'Why is sketching on paper faster and less precious than jumping straight into Figma?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish digital wireframes in Figma using information architecture principles',
        topicsCovered:
            'Information architecture, sitemaps, Figma digital wireframes',
        progressBoardLabel: 'Digital Wireframes',
        discussionPrompt:
            'What IA change made your app\'s navigation feel much simpler?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Build and share a clickable low-fidelity prototype in Figma for peer testing',
        topicsCovered:
            'Low-fidelity prototypes, clickable flows, ethical design, deceptive patterns',
        progressBoardLabel: 'Lo-Fi Prototype',
        discussionPrompt:
            'What deceptive UX pattern do you now notice everywhere online?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-060',
    title: 'Conduct UX Research and Test Early Concepts',
    category: 'UX Design & Product Design',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~18-22 hours (3 weeks)',
    shortDuration: '18-22 hours',
    estimatedWeeks: 3,
    level: 'Beginner-Int.',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Learners run usability tests on each other\'s prototypes',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-ux-design',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-ux-design/XDP~SPECIALIZATION!~google-ux-design.jpeg',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can write a structured UX research plan and usability study script',
        topicsCovered:
            'Research goals, KPIs, moderated vs. unmoderated usability studies, bias',
        progressBoardLabel: 'Research Plan',
        discussionPrompt:
            'Why is avoiding leading questions so hard—and so important—in usability tests?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Run a live usability test with cohort peers and take structured notes',
        topicsCovered:
            'Running usability sessions, note-taking spreadsheets, observing behavior',
        progressBoardLabel: 'Usability Testing',
        discussionPrompt:
            'What did a user do during testing that completely surprised you?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Synthesize findings into an affinity diagram and iterate on your prototype',
        topicsCovered:
            'Affinity diagrams, identifying themes, research insights, design iteration',
        progressBoardLabel: 'Research Insights',
        discussionPrompt:
            'How did peer usability feedback directly change your prototype?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-061',
    title: 'Create High-Fidelity Designs and Prototypes in Figma',
    category: 'UX Design & Product Design',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~25-30 hours (4 weeks)',
    shortDuration: '25-30 hours',
    estimatedWeeks: 4,
    level: 'Beginner-Int.',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Hands-on Figma design system & interactive prototype portfolio',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-ux-design',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-ux-design/XDP~SPECIALIZATION!~google-ux-design.jpeg',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can translate low-fidelity wireframes into clean visual mockups in Figma',
        topicsCovered:
            'Visual design principles, typography, color theory, iconography',
        progressBoardLabel: 'Visual Mockups',
        discussionPrompt:
            'Which typography or color adjustment made your mockup look instantly more polished?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can build reusable Figma components, design systems, and grids',
        topicsCovered:
            'Layout grids, Figma components, variants, sticker sheets, design systems',
        progressBoardLabel: 'Figma Systems',
        discussionPrompt:
            'Why do reusable components save huge amounts of time when iterating?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Build a clickable high-fidelity Figma prototype and run a peer critique',
        topicsCovered:
            'Hi-fi interactive prototypes, micro-interactions, design critiques',
        progressBoardLabel: 'Hi-Fi Prototype',
        discussionPrompt:
            'What was the most helpful critique you received from a cohort peer?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Iterate on your prototype after testing and export a case-study visual',
        topicsCovered:
            'Usability study round 2, design iteration, developer handoff prep',
        progressBoardLabel: 'Figma Handoff',
        discussionPrompt:
            'How do you prepare a Figma file so an engineer can build it without guessing?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-062',
    title: 'Build Dynamic User Interfaces (UI) for Websites',
    category: 'UX Design & Product Design',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~20-25 hours (3-4 weeks)',
    shortDuration: '20-25 hours',
    estimatedWeeks: 4,
    level: 'Intermediate',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Responsive web UX & design-to-handoff critiques',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-ux-design',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-ux-design/XDP~SPECIALIZATION!~google-ux-design.jpeg',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can plan responsive web layouts across desktop, tablet, and mobile',
        topicsCovered:
            'Responsive web UX, breakpoints, sitemaps, web wireframing',
        progressBoardLabel: 'Web Wireframes',
        discussionPrompt:
            'What changes most when designing a complex workflow for desktop vs. mobile?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can design a cohesive desktop-first UI mockup and design system',
        topicsCovered:
            'Web UI patterns, navigation bars, Adobe XD / Figma web mockups',
        progressBoardLabel: 'Web Mockups',
        discussionPrompt:
            'Which web navigation pattern feels clearest for content-heavy sites?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Complete your responsive website prototype and share a walkthrough',
        topicsCovered:
            'Interactive web prototypes, usability testing, case-study packaging',
        progressBoardLabel: 'Web Prototype',
        discussionPrompt:
            'What did you learn by adapting your mobile design instincts to a full desktop screen?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-063',
    title: 'Design a User Experience for Social Good & Prepare for Jobs',
    category: 'UX Design & Product Design',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~25 hours (4 weeks)',
    shortDuration: '25 hours',
    estimatedWeeks: 4,
    level: 'Intermediate',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Final capstone case study & peer portfolio review',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-ux-design',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-ux-design/XDP~SPECIALIZATION!~google-ux-design.jpeg',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can scope a cross-platform social-impact UX project from research to wireframes',
        topicsCovered:
            'Social-good problem framing, responsive app + web flows, wireframes',
        progressBoardLabel: 'Social Good Ideation',
        discussionPrompt:
            'What local or social challenge would you love to make easier to navigate with better UX?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Build high-fidelity mockups and prototypes for your social-good project',
        topicsCovered:
            'Cross-platform hi-fi mockups, accessibility checks, prototypes',
        progressBoardLabel: 'Social Good UI',
        discussionPrompt:
            'How did designing for accessibility first improve the experience for everyone?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Assemble your UX portfolio website and polish 3 case studies',
        topicsCovered:
            'Portfolio site setup, writing UX case studies, storytelling',
        progressBoardLabel: 'UX Portfolio',
        discussionPrompt:
            'What makes a UX case study engaging to read instead of feeling like a checklist?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Run a mock UX whiteboard/portfolio interview with a cohort peer',
        topicsCovered:
            'UX interview prep, whiteboard challenges, freelance vs. full-time',
        progressBoardLabel: 'Interview Ready',
        discussionPrompt:
            'What was the hardest interview question to answer concisely, and how will you refine it?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-064',
    title: 'Principles of UX/UI Design',
    category: 'UX Design & Product Design',
    provider: 'Meta / Coursera',
    shortProvider: 'Coursera',
    duration: '~20 hours (3-4 weeks)',
    shortDuration: '20 hours',
    estimatedWeeks: 4,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Figma fundamentals, wireframing & UI component design',
    courseUrl:
        'https://www.coursera.org/learn/foundations-user-experience-design',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~foundations-user-experience-design/XDP~COURSE!~foundations-user-experience-design.jpeg',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.coursera,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand core UX/UI principles, heuristics, and user empathy',
        topicsCovered:
            'Intro to UX/UI, Jakob Nielsen\'s heuristics, personas, user journeys',
        progressBoardLabel: 'UX Heuristics',
        discussionPrompt:
            'Which usability heuristic do you see broken most often on popular websites?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can design clean wireframes and component libraries in Figma',
        topicsCovered:
            'Figma fundamentals, grids, frames, components, interactive prototyping',
        progressBoardLabel: 'Figma Components',
        discussionPrompt:
            'How did using Auto Layout or components change your speed in Figma?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish the Little Lemon booking UI prototype and share it for peer review',
        topicsCovered:
            'UI design systems, typography, contrast, Little Lemon capstone prototype',
        progressBoardLabel: 'Meta UI Capstone',
        discussionPrompt:
            'What visual detail in your Little Lemon prototype are you most proud of?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-065',
    title: 'Introduction to User Experience Principles and Processes',
    category: 'UX Design & Product Design',
    provider: 'Univ. of Michigan / Coursera',
    shortProvider: 'Coursera',
    duration: '~10-12 hours (2-3 weeks)',
    shortDuration: '10-12 hours',
    estimatedWeeks: 3,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Academic yet practical UX research & sketching cohort',
    courseUrl:
        'https://www.coursera.org/learn/foundations-user-experience-design',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~foundations-user-experience-design/XDP~COURSE!~foundations-user-experience-design.jpeg',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can conduct contextual inquiry and identify hidden user needs',
        topicsCovered:
            'UX foundations, qualitative observation, contextual inquiry, sketching',
        progressBoardLabel: 'Contextual Inquiry',
        discussionPrompt:
            'What is the difference between what users *say* they do and what they *actually* do?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish a comparative UX critique and low-fidelity sketch prototype',
        topicsCovered:
            'Design critique methods, ideation, rapid sketching, evaluation',
        progressBoardLabel: 'UX Critique',
        discussionPrompt:
            'How do you give honest, constructive design feedback without sounding harsh?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-066',
    title: 'Responsive Web Design Certification (v9)',
    category: 'UX Design & Product Design',
    provider: 'freeCodeCamp',
    shortProvider: 'freeCodeCamp',
    duration: '~300 hours (6 weeks)',
    shortDuration: '300 hours',
    estimatedWeeks: 6,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Essential UI implementation & accessibility skills for designers',
    courseUrl: 'https://www.freecodecamp.org/learn/responsive-web-design-v9',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone: 'I can structure clean, semantic, and accessible HTML pages',
        topicsCovered:
            'Semantic HTML, forms, links, images, accessibility best practices',
        progressBoardLabel: 'Semantic HTML',
        discussionPrompt:
            'Why does semantic HTML matter just as much for screen-reader users as for SEO?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can style typography, color, and spacing using modern CSS',
        topicsCovered:
            'CSS selectors, box model, typography, custom properties, color',
        progressBoardLabel: 'CSS Styling',
        discussionPrompt:
            'Which visual design principle made the biggest difference in your layouts?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish two responsive layout projects using Flexbox and CSS Grid',
        topicsCovered:
            'Flexbox, CSS Grid, media queries, mobile-first responsive design',
        progressBoardLabel: 'Flexbox & Grid',
        discussionPrompt:
            'When do you find yourself reaching for Flexbox versus CSS Grid?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Finish the Product Landing Page / Portfolio projects and share screenshots',
        topicsCovered:
            'Complex layouts, CSS animations, transforms, visual polish',
        progressBoardLabel: 'Layout Projects',
        discussionPrompt:
            'What peer feedback helped you spot a usability issue you hadn\'t noticed?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Complete all 5 required Certification Projects and run accessibility checks',
        topicsCovered:
            'Final project polish, responsiveness testing, code review',
        progressBoardLabel: '5 Projects Done',
        discussionPrompt:
            'Which of your 5 projects best reflects your personal design taste, and why?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Pass the Responsive Web Design Certification exam and claim your credential',
        topicsCovered:
            'Exam prep, accessibility/layout review, certification exam',
        progressBoardLabel: 'RWD Cert Earned',
        discussionPrompt:
            'Now that you can build responsive pages from scratch, what will you design next?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-067',
    title: 'Design Thinking & UX Fundamentals',
    category: 'UX Design & Product Design',
    provider: 'IBM SkillsBuild',
    shortProvider: 'IBM SkillsBuild',
    duration: '3-10 hours (2 weeks)',
    shortDuration: '3-10 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Enterprise Design Thinking framework & team empathy mapping',
    courseUrl: 'https://skillsbuild.org/learning-catalog',
    thumbnailUrl:
        'https://skillsbuild.org/api/social-image/2026/07/CourseCatalog_FB_LinkedIn.v3.jpg',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can frame user problems using empathy maps and Design Thinking hills',
        topicsCovered:
            'Enterprise Design Thinking, user empathy, problem statements, ideation',
        progressBoardLabel: 'Empathy & Framing',
        discussionPrompt:
            'Think of an app you find frustrating—what user need did the designers miss?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the Design Thinking playback activity and earn your IBM badge',
        topicsCovered:
            'Rapid prototyping, user feedback loops (playbacks), iteration',
        progressBoardLabel: 'Design Thinking Badge',
        discussionPrompt:
            'Why is testing a rough prototype early better than perfecting a design in isolation?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-068',
    title: 'Accessibility Fundamentals for Web & Product Teams',
    category: 'UX Design & Product Design',
    provider: 'Microsoft Learn',
    shortProvider: 'Microsoft Learn',
    duration: '~2-4 hours (2 weeks)',
    shortDuration: '2-4 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Inclusive design audits & WCAG awareness sprints',
    courseUrl: 'https://learn.microsoft.com/en-us/training/',
    thumbnailUrl:
        'https://learn.microsoft.com/en-us/media/open-graph-image.png',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain the core WCAG principles (Perceivable, Operable, Understandable, Robust)',
        topicsCovered:
            'Disability models, assistive technologies, WCAG fundamentals',
        progressBoardLabel: 'WCAG Foundations',
        discussionPrompt:
            'What design choice did you think was \\"purely aesthetic\\" that affects accessibility?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Run a quick accessibility audit on a favorite website and earn your badge',
        topicsCovered:
            'Color contrast, keyboard navigation, alt text, inclusive checklists',
        progressBoardLabel: 'Accessibility Badge',
        discussionPrompt:
            'What did you discover when navigating a familiar site using only your keyboard?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-069',
    title: 'Digital Skills: Succeeding in a Digital World',
    category: 'UX Design & Product Design',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '24 hours (3 weeks)',
    shortDuration: '24 hours',
    estimatedWeeks: 3,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Digital identity, collaboration & user-centric digital literacy',
    courseUrl: 'https://www.open.edu/openlearn/work-skills',
    thumbnailUrl:
        'https://iad.microlink.io/lvMM3uI-PtCqN2KNtaE6tQV6BskaDDjXWRcFSGA9OohKyg8LMP4TyAr90UJP26dEMQlk5Vgen_k6bpkDNgnfkg.png',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can audit my digital footprint and evaluate online information critically',
        topicsCovered:
            'Digital identity, information literacy, evaluating digital sources',
        progressBoardLabel: 'Digital Identity',
        discussionPrompt:
            'How deliberately are you shaping your professional digital presence right now?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can use digital collaboration tools effectively while staying safe online',
        topicsCovered:
            'Online collaboration, digital security habits, managing digital overload',
        progressBoardLabel: 'Digital Collaboration',
        discussionPrompt:
            'What is one digital habit you want to change to protect your focus or privacy?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Pass the final badge quiz and earn your OpenLearn digital badge',
        topicsCovered:
            'Digital problem-solving, lifelong learning strategies, assessment',
        progressBoardLabel: 'Digital Skills Badge',
        discussionPrompt:
            'How will you use these digital tools to stay consistent in future cohorts?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-070',
    title: 'Google UX Design Professional Certificate (Full Track)',
    category: 'UX Design & Product Design',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~6 months (8 weeks/track)',
    shortDuration: '6 months',
    estimatedWeeks: 8,
    level: 'Beginner',
    costTier: 'Paid w/ Financial Aid',
    costDetails: 'Paid w/ financial aid (courses auditable)',
    bestFor: 'Flagship multi-cohort track for aspiring UX generalists',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-ux-design',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-ux-design/XDP~SPECIALIZATION!~google-ux-design.jpeg',
    journeyCategory: JourneyCategory.productManagement,
    resourceType: ResourceType.coursera,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand UX foundations, design sprints, and user-centered design',
        topicsCovered:
            'Course 1: UX roles, design thinking, equity-focused design',
        progressBoardLabel: 'Phase 1: Foundations',
        discussionPrompt:
            'What UX problem in your daily life would you love to redesign?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can run user interviews, build personas, and define problem statements',
        topicsCovered:
            'Course 2: Empathy maps, personas, user journeys, Crazy Eights',
        progressBoardLabel: 'Empathize & Define',
        discussionPrompt:
            'How did user research challenge your initial assumptions about your app?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish storyboards, paper wireframes, and a clickable lo-fi prototype',
        topicsCovered:
            'Course 3: Storyboards, IA, sitemaps, Figma lo-fi prototypes',
        progressBoardLabel: 'Lo-Fi Prototypes',
        discussionPrompt:
            'What flow felt clunkiest until you actually clicked through your lo-fi prototype?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Run a moderated usability study and synthesize findings into insights',
        topicsCovered:
            'Course 4: Research plans, usability testing, affinity diagrams',
        progressBoardLabel: 'UX Research',
        discussionPrompt:
            'What is the most valuable lesson you learned from watching someone use your design?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone: 'Build high-fidelity mockups and a design system in Figma',
        topicsCovered:
            'Course 5: Typography, color, Figma components, hi-fi prototypes',
        progressBoardLabel: 'Hi-Fi Figma',
        discussionPrompt:
            'How did building a sticker sheet speed up your mockup creation?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Design a responsive website UI across mobile and desktop breakpoints',
        topicsCovered: 'Course 6: Responsive web UX, sitemaps, web mockups',
        progressBoardLabel: 'Responsive Web UX',
        discussionPrompt:
            'What desktop-specific affordances did you add that wouldn\'t fit on mobile?',
      ),
      CourseWeekBreakdown(
        weekNumber: 7,
        weekLabel: 'Week 7',
        milestone:
            'Complete a cross-platform social-good UX project from scratch',
        topicsCovered:
            'Course 7 (Pt 1): Social good framing, cross-platform prototyping',
        progressBoardLabel: 'Social Good UX',
        discussionPrompt:
            'How does designing for social impact change how you define project success?',
      ),
      CourseWeekBreakdown(
        weekNumber: 8,
        weekLabel: 'Week 8',
        milestone:
            'Publish your UX portfolio with 3 case studies and practice interviews',
        topicsCovered:
            'Course 7 (Pt 2): Portfolio site, case studies, interview prep',
        progressBoardLabel: 'UX Portfolio Live',
        discussionPrompt:
            'Which of your 3 portfolio case studies tells the strongest story?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-071',
    title: 'Fundamentals of Digital Marketing',
    category: 'Digital Marketing & Content',
    provider: 'Google Skillshop',
    shortProvider: 'Google Skillshop',
    duration: '40 hours (6 weeks)',
    shortDuration: '40 hours',
    estimatedWeeks: 6,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge/award',
    bestFor: 'Flagship 17-module cohort covering strategy, SEO, email & ads',
    courseUrl:
        'https://skillshop.exceedlms.com/student/collection/1830706-fundamentals-of-digital-marketing',
    thumbnailUrl:
        'https://storage.googleapis.com/exceedlms-external-uploads-production/uploads/resource_course_pictures/targets/3240055/w550/fodmherocoverart1100x620.png',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can map a digital marketing strategy around clear customer personas',
        topicsCovered:
            'Modules 1-3: Digital strategy, online opportunity, digital customers',
        progressBoardLabel: 'Strategy & Customers',
        discussionPrompt:
            'If you launched a brand tomorrow, who is your exact first customer and why?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can plan engaging content and use business data to spot opportunities',
        topicsCovered:
            'Modules 4-6: Content creation, business data/analytics, social media',
        progressBoardLabel: 'Content & Data',
        discussionPrompt:
            'What metric matters most for the type of project or business you want to grow?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I understand how SEO and SEM help customers find a business through search',
        topicsCovered:
            'Modules 7-9: Search fundamentals, websites/apps, online shopping UX',
        progressBoardLabel: 'Search & Web UX',
        discussionPrompt:
            'What makes you click a search result—and what makes you bounce in 5 seconds?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can choose the right paid, owned, and local channels for a realistic budget',
        topicsCovered:
            'Modules 10-12: International reach, budgeting, local customer reach',
        progressBoardLabel: 'Channels & Budget',
        discussionPrompt:
            'If you only had \$100 to test a marketing channel, where would you spend it?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'I can design effective email and video campaigns for different funnel stages',
        topicsCovered:
            'Modules 13-15: Email campaigns, video marketing, Google Marketing tools',
        progressBoardLabel: 'Email & Video',
        discussionPrompt:
            'Which brand email or short video actually convinced you to take action recently?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Pass the final Skillshop assessment and earn your Google Digital Marketing award',
        topicsCovered:
            'Final review, selecting the right tool stack, Skillshop award',
        progressBoardLabel: 'Google Mktg Award',
        discussionPrompt:
            'Which marketing skill from these 17 modules do you want to test next?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-072',
    title: 'Digital Marketing Certification Course',
    category: 'Digital Marketing & Content',
    provider: 'HubSpot Academy',
    shortProvider: 'HubSpot Academy',
    duration: '3.5 hours (2 weeks)',
    shortDuration: '3.5 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Fast 2-week cohort covering inbound, SEO, social & email',
    courseUrl: 'https://academy.hubspot.com/courses/digital-marketing',
    thumbnailUrl:
        'https://137828.fs1.hubspotusercontent-na1.net/hubfs/137828/rectangle-L2V4%20Designing%20for%20%20the%20Digital%20Consumer%20Mind%20Thumbnail-1.png',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can build an inbound-first digital marketing and SEO foundation',
        topicsCovered:
            'Inbound fundamentals, website optimization, content strategy',
        progressBoardLabel: 'Inbound & SEO',
        discussionPrompt:
            'Why does helpful, human-centered content usually outperform aggressive ad copy?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Pass the HubSpot certification exam and add the credential to LinkedIn',
        topicsCovered:
            'Email, social media, paid advertising, reporting, certification exam',
        progressBoardLabel: 'HubSpot Mktg Cert',
        discussionPrompt:
            'What is the single biggest gap in most small businesses\' marketing funnels?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-073',
    title: 'Social Media Marketing Certification Course',
    category: 'Digital Marketing & Content',
    provider: 'HubSpot Academy',
    shortProvider: 'HubSpot Academy',
    duration: '5.5 hours (2 weeks)',
    shortDuration: '5.5 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor:
        'Strategy, content calendars & ROI; great for peer campaign critiques',
    courseUrl: 'https://academy.hubspot.com/courses/social-media',
    thumbnailUrl:
        'https://api.microlink.io/?url=https%3A%2F%2Facademy.hubspot.com%2Fcourses%2Fsocial-media&screenshot=true&meta=false&embed=screenshot.url',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can design a cohesive social media strategy and content calendar',
        topicsCovered:
            'Social strategy, social listening, building community, content creation',
        progressBoardLabel: 'Social Strategy',
        discussionPrompt:
            'Which platform fits your voice best, and what makes content native to it?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Pass the Social Media exam and share a sample campaign post with peers',
        topicsCovered:
            'Social advertising, measuring ROI, crisis management, cert exam',
        progressBoardLabel: 'Social Cert Earned',
        discussionPrompt:
            'How would you measure whether a social campaign drove value beyond \\"likes\\"?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-074',
    title: 'Content Marketing Certification Course',
    category: 'Digital Marketing & Content',
    provider: 'HubSpot Academy',
    shortProvider: 'HubSpot Academy',
    duration: '~6-7 hours (3 weeks)',
    shortDuration: '6-7 hours',
    estimatedWeeks: 3,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Storytelling, blogging frameworks & long-term content plans',
    courseUrl: 'https://academy.hubspot.com/courses/content-marketing',
    thumbnailUrl:
        'https://api.microlink.io/?url=https%3A%2F%2Facademy.hubspot.com%2Fcourses%2Fcontent-marketing&screenshot=true&meta=false&embed=screenshot.url',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can craft brand storytelling and build a repeatable content framework',
        topicsCovered:
            'Power of storytelling, content frameworks, long-term planning',
        progressBoardLabel: 'Storytelling & Plan',
        discussionPrompt:
            'What makes a brand story feel authentic rather than forced or salesy?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Draft a high-performing blog/article outline and share it for peer critique',
        topicsCovered:
            'Generating ideas, blog structure, historical SEO optimization',
        progressBoardLabel: 'Blog & SEO Draft',
        discussionPrompt:
            'What topic could you write 1,000 words on without running out of useful examples?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Pass the Content Marketing exam and earn your HubSpot certification',
        topicsCovered:
            'Content promotion, repurposing, measuring ROI, certification exam',
        progressBoardLabel: 'Content Cert Earned',
        discussionPrompt:
            'How can you repurpose one strong piece of content across 3 channels?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-075',
    title: 'Email Marketing Certification Course',
    category: 'Digital Marketing & Content',
    provider: 'HubSpot Academy',
    shortProvider: 'HubSpot Academy',
    duration: '4 hours (2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Segmentation, copywriting, A/B testing & deliverability',
    courseUrl:
        'https://academy.hubspot.com/courses/email-marketing-certification-en',
    thumbnailUrl:
        'https://api.microlink.io/?url=https%3A%2F%2Facademy.hubspot.com%2Fcourses%2Femail-marketing-certification-en&screenshot=true&meta=false&embed=screenshot.url',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can segment an email list and maintain strong deliverability and compliance',
        topicsCovered:
            'Email strategy, segmentation, contact management, deliverability',
        progressBoardLabel: 'Segmentation & Trust',
        discussionPrompt:
            'Why is a small, engaged email list far more valuable than a huge unengaged one?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Complete the practical email exercise, pass the exam, and earn your cert',
        topicsCovered:
            'Email design, copywriting, personalization, A/B testing, analytics',
        progressBoardLabel: 'Email Cert Earned',
        discussionPrompt:
            'What subject line style makes you genuinely want to open an email?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-076',
    title: 'Inbound Marketing Certification Course',
    category: 'Digital Marketing & Content',
    provider: 'HubSpot Academy',
    shortProvider: 'HubSpot Academy',
    duration: '~3 hours (1-2 weeks)',
    shortDuration: '3 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Buyer personas, flywheel model & customer journey mapping',
    courseUrl: 'https://academy.hubspot.com/courses/inbound',
    thumbnailUrl:
        'https://api.microlink.io/?url=https%3A%2F%2Facademy.hubspot.com%2Fcourses%2Finbound&screenshot=true&meta=false&embed=screenshot.url',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone: 'I can define buyer personas and map the customer flywheel',
        topicsCovered:
            'Inbound methodology, buyer personas, buyer\'s journey, flywheel model',
        progressBoardLabel: 'Inbound Flywheel',
        discussionPrompt:
            'How does the flywheel model change how you think about customer retention?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Pass the Inbound Marketing exam and earn your HubSpot certification',
        topicsCovered:
            'Aligning marketing, sales & service around shared goals, cert exam',
        progressBoardLabel: 'Inbound Cert Earned',
        discussionPrompt:
            'Where is the biggest friction point in a typical customer\'s buying journey?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-077',
    title: 'Google Analytics Certification',
    category: 'Digital Marketing & Content',
    provider: 'Google Skillshop',
    shortProvider: 'Google Skillshop',
    duration: '~4-6 hours (2 weeks)',
    shortDuration: '4-6 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'GA4 setup, event tracking & marketing attribution sprints',
    courseUrl:
        'https://skillshop.exceedlms.com/student/catalog/list?category_ids=2844-google-ads-certifications%3Fuse_local%3Dtrue&locale=fr',
    thumbnailUrl:
        'https://storage.googleapis.com/exceedlms-external-uploads-production/uploads/categories/pictures/2844/original/google-ads-cards-google-ads-certification.png',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can set up GA4 properties, data streams, and custom conversion events',
        topicsCovered:
            'GA4 architecture, account setup, event-based tracking, key events',
        progressBoardLabel: 'GA4 Setup',
        discussionPrompt:
            'What user action on a website or app matters most to track as a conversion?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Build custom GA4 exploration reports and earn your Google Analytics cert',
        topicsCovered:
            'Audiences, attribution models, Exploration reports, certification exam',
        progressBoardLabel: 'GA4 Cert Earned',
        discussionPrompt:
            'How can attribution reports stop a team from cutting a channel that assists sales?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-078',
    title: 'Google Ads Search Certification',
    category: 'Digital Marketing & Content',
    provider: 'Google Skillshop',
    shortProvider: 'Google Skillshop',
    duration: '~3-4 hours (1-2 weeks)',
    shortDuration: '3-4 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Keyword strategy, bidding & search campaign setup',
    courseUrl:
        'https://skillshop.exceedlms.com/student/catalog/list?category_ids=2844-google-ads-certifications%3Fuse_local%3Dtrue&locale=fr',
    thumbnailUrl:
        'https://storage.googleapis.com/exceedlms-external-uploads-production/uploads/categories/pictures/2844/original/google-ads-cards-google-ads-certification.png',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can structure Google Search campaigns with intent-driven keyword match types',
        topicsCovered:
            'Search campaign structure, keyword research, match types, Ad Rank',
        progressBoardLabel: 'Search Structure',
        discussionPrompt:
            'What is the difference between a high-volume keyword and a high-intent keyword?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Optimize Responsive Search Ads and earn your Google Ads Search cert',
        topicsCovered:
            'Smart Bidding, RSA ad copy, Quality Score, certification exam',
        progressBoardLabel: 'Search Ads Cert',
        discussionPrompt:
            'How does improving Quality Score lower your cost per click?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-079',
    title: 'Google Ads Display Certification',
    category: 'Digital Marketing & Content',
    provider: 'Google Skillshop',
    shortProvider: 'Google Skillshop',
    duration: '~3 hours (1-2 weeks)',
    shortDuration: '3 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Audience targeting & display ad creative best practices',
    courseUrl:
        'https://skillshop.exceedlms.com/student/catalog/list?category_ids=2844-google-ads-certifications%3Fuse_local%3Dtrue&locale=fr',
    thumbnailUrl:
        'https://storage.googleapis.com/exceedlms-external-uploads-production/uploads/categories/pictures/2844/original/google-ads-cards-google-ads-certification.png',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can target high-intent audiences using Google Display segments',
        topicsCovered:
            'Display network fundamentals, affinity/in-market/remarketing audiences',
        progressBoardLabel: 'Display Targeting',
        discussionPrompt:
            'When is Display advertising better for awareness vs. direct response?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Configure Responsive Display Ads and earn your Google Ads Display cert',
        topicsCovered:
            'Responsive Display Ads, placement controls, bidding, certification exam',
        progressBoardLabel: 'Display Ads Cert',
        discussionPrompt:
            'What makes a display banner catch attention without feeling spammy?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-080',
    title: 'Google Ads Video Certification',
    category: 'Digital Marketing & Content',
    provider: 'Google Skillshop',
    shortProvider: 'Google Skillshop',
    duration: '~4 hours (1-2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'YouTube ad formats, storytelling & campaign measurement',
    courseUrl:
        'https://skillshop.exceedlms.com/student/catalog/list?category_ids=2844-google-ads-certifications%3Fuse_local%3Dtrue&locale=fr',
    thumbnailUrl:
        'https://storage.googleapis.com/exceedlms-external-uploads-production/uploads/categories/pictures/2844/original/google-ads-cards-google-ads-certification.png',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can match YouTube ad formats to awareness, consideration, and action goals',
        topicsCovered:
            'YouTube ABCD creative framework, skippable/non-skippable/bumper ads',
        progressBoardLabel: 'YouTube Formats',
        discussionPrompt:
            'What happens in the first 5 seconds of a YouTube ad that makes you keep watching?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Measure YouTube campaign lift and earn your Google Ads Video cert',
        topicsCovered:
            'Video targeting, brand lift measurement, conversion tracking, cert exam',
        progressBoardLabel: 'Video Ads Cert',
        discussionPrompt:
            'How can small brands create compelling video ads without a studio budget?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-081',
    title: 'Google Ads Measurement Certification',
    category: 'Digital Marketing & Content',
    provider: 'Google Skillshop',
    shortProvider: 'Google Skillshop',
    duration: '~3-4 hours (1-2 weeks)',
    shortDuration: '3-4 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Conversion tracking & ROI attribution for marketers',
    courseUrl:
        'https://skillshop.exceedlms.com/student/catalog/list?category_ids=2844-google-ads-certifications%3Fuse_local%3Dtrue&locale=fr',
    thumbnailUrl:
        'https://storage.googleapis.com/exceedlms-external-uploads-production/uploads/categories/pictures/2844/original/google-ads-cards-google-ads-certification.png',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can translate business objectives into measurable Google Ads KPIs',
        topicsCovered:
            'Marketing objectives, conversion tracking setup, Google Tag basics',
        progressBoardLabel: 'Measurement KPIs',
        discussionPrompt:
            'Why do vanity metrics like impressions mislead teams without conversion tracking?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Evaluate attribution and cross-channel ROI and earn your Measurement cert',
        topicsCovered:
            'Data-driven attribution, incrementality, optimizing campaigns, cert exam',
        progressBoardLabel: 'Measurement Cert',
        discussionPrompt:
            'What conversion action would you prioritize if you could only optimize for one?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-082',
    title: 'AI-Powered Performance Ads Certification',
    category: 'Digital Marketing & Content',
    provider: 'Google Skillshop',
    shortProvider: 'Google Skillshop',
    duration: '~3-4 hours (1-2 weeks)',
    shortDuration: '3-4 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Performance Max & AI-driven campaign optimization',
    courseUrl:
        'https://skillshop.exceedlms.com/student/catalog/list?category_ids=2844-google-ads-certifications%3Fuse_local%3Dtrue&locale=fr',
    thumbnailUrl:
        'https://storage.googleapis.com/exceedlms-external-uploads-production/uploads/categories/pictures/2844/original/google-ads-cards-google-ads-certification.png',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand how Google AI powers Performance Max and automated bidding',
        topicsCovered:
            'AI-powered ads overview, Performance Max, audience signals',
        progressBoardLabel: 'AI Ads & PMax',
        discussionPrompt:
            'What human inputs (like creative and first-party data) still determine AI ad success?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Optimize asset groups and earn your AI-Powered Performance Ads cert',
        topicsCovered:
            'Asset group best practices, budget pacing, reporting, cert exam',
        progressBoardLabel: 'AI Ads Cert Earned',
        discussionPrompt:
            'How does your role as a marketer shift when bidding is mostly automated?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-083',
    title: 'Introduction to Marketing',
    category: 'Digital Marketing & Content',
    provider: 'Wharton / Coursera',
    shortProvider: 'Coursera',
    duration: '~10 hours (2-3 weeks)',
    shortDuration: '10 hours',
    estimatedWeeks: 3,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Branding, customer centricity & go-to-market case discussions',
    courseUrl: 'https://www.coursera.org/learn/wharton-marketing',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~wharton-marketing/XDP~COURSE!~wharton-marketing.jpeg',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can apply Wharton\'s branding and positioning frameworks to real products',
        topicsCovered:
            'Brand equity, positioning, STP (Segmentation, Targeting, Positioning)',
        progressBoardLabel: 'Wharton Branding',
        discussionPrompt:
            'What brand do you admire most for its crystal-clear positioning?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I understand customer centricity, CLV, and go-to-market pricing',
        topicsCovered:
            'Customer lifetime value (CLV), customer centricity, pricing, go-to-market',
        progressBoardLabel: 'Customer Centricity',
        discussionPrompt:
            'Why is focusing on your best 20% of customers often smarter than chasing everyone?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-084',
    title: 'HubSpot Reporting Certification',
    category: 'Digital Marketing & Content',
    provider: 'HubSpot Academy',
    shortProvider: 'HubSpot Academy',
    duration: '6 hours (2 weeks)',
    shortDuration: '6 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Marketing/sales dashboards & data-driven storytelling',
    courseUrl: 'https://academy.hubspot.com/courses',
    thumbnailUrl:
        'https://api.microlink.io/?url=https%3A%2F%2Facademy.hubspot.com%2Fcourses&screenshot=true&meta=false&embed=screenshot.url',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can design clean marketing and sales dashboards that answer key questions',
        topicsCovered:
            'Data literacy, designing reports, HubSpot custom report builder',
        progressBoardLabel: 'Report Design',
        discussionPrompt:
            'What is one chart on a dashboard you\'ve seen that was totally unnecessary?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Build an executive-ready HubSpot dashboard and earn your certification',
        topicsCovered:
            'Cross-object reporting, dashboard storytelling, certification exam',
        progressBoardLabel: 'Reporting Cert',
        discussionPrompt:
            'How do you present bad campaign numbers honestly while proposing a clear fix?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-085',
    title: 'Meta Social Media Marketing Professional Certificate',
    category: 'Digital Marketing & Content',
    provider: 'Meta / Coursera',
    shortProvider: 'Coursera',
    duration: '~5 months (8 weeks/track)',
    shortDuration: '5 months',
    estimatedWeeks: 8,
    level: 'Beginner',
    costTier: 'Paid w/ Financial Aid',
    costDetails: 'Paid w/ financial aid (courses auditable)',
    bestFor: 'Multi-cohort track for social media managers & freelancers',
    courseUrl:
        'https://www.coursera.org/professional-certificates/facebook-social-media-marketing',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~facebook-social-media-marketing/XDP~SPECIALIZATION!~facebook-social-media-marketing.jpeg',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can align social media goals with business objectives across platforms',
        topicsCovered:
            'Course 1: Social landscape, SMART goals, target audience personas',
        progressBoardLabel: 'Social Foundations',
        discussionPrompt:
            'Which social platform is most underutilized in your niche right now?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can build a content calendar and manage an engaged online community',
        topicsCovered:
            'Course 2: Content pillars, copywriting, visual storytelling, community',
        progressBoardLabel: 'Social Content',
        discussionPrompt:
            'What type of post sparks genuine conversation rather than passive scrolling?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can launch structured ad campaigns inside Meta Ads Manager',
        topicsCovered:
            'Courses 3-4: Meta Ads Manager, campaign objectives, ad targeting',
        progressBoardLabel: 'Meta Ads Setup',
        discussionPrompt:
            'How do you avoid wasting ad budget when testing a new audience?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Run A/B creative tests, measure ROAS, and complete your campaign pitch',
        topicsCovered:
            'Course 5: A/B testing, Meta Pixel, campaign reporting, capstone pitch',
        progressBoardLabel: 'Meta Mktg Capstone',
        discussionPrompt:
            'What surprised you most about interpreting ad performance data?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-086',
    title: 'Google Digital Marketing & E-commerce Certificate',
    category: 'Digital Marketing & Content',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~6 months (8 weeks/track)',
    shortDuration: '6 months',
    estimatedWeeks: 8,
    level: 'Beginner',
    costTier: 'Paid w/ Financial Aid',
    costDetails: 'Paid w/ financial aid (courses auditable)',
    bestFor: 'Full-funnel digital marketing, SEO, Shopify & email track',
    courseUrl: 'https://grow.google/certificates',
    thumbnailUrl: 'https://grow.google/root/static/images/og-image.png',
    journeyCategory: JourneyCategory.marketing,
    resourceType: ResourceType.coursera,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand digital marketing funnels, customer journeys, and attribution',
        topicsCovered:
            'Course 1: Foundations of digital marketing, marketing funnels, KPIs',
        progressBoardLabel: 'Funnel Foundations',
        discussionPrompt:
            'Where do most online businesses lose potential customers in their funnel?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can optimize websites for SEO and run Google Search/Display ads',
        topicsCovered:
            'Course 2: SEO fundamentals, keyword research, SEM, paid search',
        progressBoardLabel: 'SEO & SEM',
        discussionPrompt:
            'What SEO quick win could improve almost any small business website?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can build engaging social media and email marketing campaigns',
        topicsCovered:
            'Courses 3-4: Social media marketing, email automation, Mailchimp/HubSpot',
        progressBoardLabel: 'Social & Email',
        discussionPrompt:
            'How do social media and email work together as a one-two punch?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can analyze campaign performance with GA4 and marketing spreadsheets',
        topicsCovered:
            'Course 5: Marketing analytics, GA4, spreadsheets, stakeholder reports',
        progressBoardLabel: 'Marketing Analytics',
        discussionPrompt:
            'Which metric tells you whether traffic is actually high-quality?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'I can set up an online store and optimize checkout conversion flows',
        topicsCovered:
            'Course 6: E-commerce platforms (Shopify), product listings, checkout UX',
        progressBoardLabel: 'E-Commerce Store',
        discussionPrompt:
            'What friction at checkout makes you abandon an online shopping cart?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Build a customer retention plan and complete your e-commerce portfolio',
        topicsCovered:
            'Course 7: Customer loyalty, retention, portfolio & job prep',
        progressBoardLabel: 'Retention & Portfolio',
        discussionPrompt:
            'Why is keeping an existing customer cheaper and more impactful than acquiring a new one?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-087',
    title: 'Learning How to Learn',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'Deep Teaching Solutions / Coursera',
    shortProvider: 'Coursera',
    duration: '~15 hours (3-4 weeks)',
    shortDuration: '15 hours',
    estimatedWeeks: 4,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor:
        'Ideal FinishX onboarding cohort; builds study habits & accountability',
    courseUrl: 'https://www.coursera.org/learn/learning-how-to-learn',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~learning-how-to-learn/XDP~COURSE!~learning-how-to-learn.jpeg',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can switch intentionally between Focused and Diffuse thinking modes',
        topicsCovered:
            'Focused vs. diffuse mode, overcoming procrastination, Pomodoro technique',
        progressBoardLabel: 'Focused vs Diffuse',
        discussionPrompt:
            'When do your best creative breakthroughs happen—at your desk or on a walk?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can use chunking and spaced repetition to retain complex skills',
        topicsCovered:
            'Chunking, illusions of competence, recall, spaced repetition',
        progressBoardLabel: 'Chunking & Recall',
        discussionPrompt:
            'How can you replace passive rereading with active recall in this cohort?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can apply memory palaces, sleep habits, and test-taking strategies',
        topicsCovered:
            'Memory techniques, sleep & learning, avoiding choking on tests',
        progressBoardLabel: 'Memory & Habits',
        discussionPrompt:
            'What is one study habit you\'re changing permanently after this course?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-088',
    title: 'The Science of Well-Being',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'Yale Univ. / Coursera',
    shortProvider: 'Coursera',
    duration: '~19 hours (4-6 weeks)',
    shortDuration: '19 hours',
    estimatedWeeks: 6,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor:
        'Weekly rewirement habit challenges tailor-made for peer check-ins',
    courseUrl: 'https://www.coursera.org/learn/the-science-of-well-being',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~the-science-of-well-being/XDP~COURSE!~the-science-of-well-being.jpeg',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I have measured my baseline happiness and spotted \\"miswanting\\" traps',
        topicsCovered:
            'PERMA/happiness baselines, misconceptions about money/grades/status',
        progressBoardLabel: 'Baseline & Traps',
        discussionPrompt:
            'Which common cultural definition of success turned out to have the weakest link to happiness?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I understand why our minds mispredict happiness and how to counter biases',
        topicsCovered:
            'Annoying features of the mind, hedonic adaptation, social comparison',
        progressBoardLabel: 'Overcoming Biases',
        discussionPrompt:
            'How does hedonic adaptation explain why shiny new purchases lose their thrill so fast?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I am practicing daily gratitude, savoring, and social connection habits',
        topicsCovered:
            'Stuff that really makes us happy: kindness, social connection, gratitude',
        progressBoardLabel: 'Gratitude & Kindness',
        discussionPrompt:
            'Share one small act of kindness or savoring you practiced this week!',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Complete your 4-week \\"Rewirement\\" challenge with cohort accountability',
        topicsCovered:
            'Sleep, exercise, meditation, WOOP goal-setting, final rewirement',
        progressBoardLabel: 'Rewirement Done',
        discussionPrompt:
            'Which rewirement habit stuck best thanks to checking in with your peers?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-089',
    title: 'Successful Negotiation: Essential Strategies and Skills',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'Univ. of Michigan / Coursera',
    shortProvider: 'Coursera',
    duration: '~17 hours (3-4 weeks)',
    shortDuration: '17 hours',
    estimatedWeeks: 4,
    level: 'Beginner-Int.',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Live peer-to-peer negotiation roleplay exercises',
    courseUrl: 'https://www.coursera.org/learn/negotiation-skills',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~negotiation-skills/XDP~COURSE!~negotiation-skills.jpeg',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can prepare a negotiation using BATNA, reservation price, and ZOPA',
        topicsCovered:
            'Position vs. interest-based negotiation, BATNA, ZOPA, planning',
        progressBoardLabel: 'BATNA & ZOPA',
        discussionPrompt:
            'Why does knowing your walk-away alternative (BATNA) give you calm confidence?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can use ethical persuasion and psychological tools (anchoring, framing)',
        topicsCovered:
            'Cross-cultural negotiation, ethics, anchoring, framing, power',
        progressBoardLabel: 'Persuasion Tools',
        discussionPrompt:
            'Have you ever seen an anchoring tactic used in a salary or price negotiation?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Complete a live peer negotiation roleplay and review contract principles',
        topicsCovered:
            'Contract fundamentals, value creation vs. claiming, live negotiation',
        progressBoardLabel: 'Negotiation Roleplay',
        discussionPrompt:
            'What did you learn about your own negotiation style during the live practice?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-090',
    title: 'Effective Communication in the Workplace',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '24 hours (3 weeks)',
    shortDuration: '24 hours',
    estimatedWeeks: 3,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor:
        'Active listening, verbal/non-verbal skills & workplace reflections',
    courseUrl:
        'https://www.open.edu/openlearn/mod/oucontent/view.php?id=87012&section=2',
    thumbnailUrl:
        'https://api.microlink.io/?url=https%3A%2F%2Fwww.open.edu%2Fopenlearn%2Fmod%2Foucontent%2Fview.php%3Fid%3D87012%26section%3D2&screenshot=true&meta=false&embed=screenshot.url',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can practice active listening and spot my own communication filters',
        topicsCovered:
            'Verbal vs. non-verbal communication, active listening, filters',
        progressBoardLabel: 'Active Listening',
        discussionPrompt:
            'When was the last time a misunderstanding happened from assumptions rather than bad intent?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can adapt my message clearly for different audiences and tough talks',
        topicsCovered:
            'Audience awareness, written clarity, constructive feedback, conflict',
        progressBoardLabel: 'Clear Messaging',
        discussionPrompt:
            'What upcoming conversation can you prepare for more thoughtfully using this framework?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Complete the final reflection activities and earn your OpenLearn digital badge',
        topicsCovered:
            'Cross-team communication, remote etiquette, digital badge assessment',
        progressBoardLabel: 'Comm Badge Earned',
        discussionPrompt:
            'What communication habit are you committing to practice in our cohort chat?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-091',
    title: 'Leadership and Followership',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '24 hours (3 weeks)',
    shortDuration: '24 hours',
    estimatedWeeks: 3,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + statement',
    bestFor: 'Leadership reflection journals & group discussions',
    courseUrl: 'https://www.open.edu/openlearn/work-skills',
    thumbnailUrl:
        'https://iad.microlink.io/lvMM3uI-PtCqN2KNtaE6tQV6BskaDDjXWRcFSGA9OohKyg8LMP4TyAr90UJP26dEMQlk5Vgen_k6bpkDNgnfkg.png',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can articulate what effective leadership looks like beyond formal job titles',
        topicsCovered:
            'Leadership theories, traits vs. behaviors, informal leadership',
        progressBoardLabel: 'Leadership Basics',
        discussionPrompt:
            'Who is the best leader you\'ve worked with, and what specific behavior set them apart?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I understand the active role of followership in high-performing teams',
        topicsCovered:
            'Followership styles, psychological safety, navigating challenges',
        progressBoardLabel: 'Active Followership',
        discussionPrompt:
            'Why is "courageous followership" just as important as strong leadership?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Complete your personal leadership action plan and earn your Statement',
        topicsCovered:
            'Self-assessment, leading change, Statement of Participation',
        progressBoardLabel: 'Leadership Statement',
        discussionPrompt:
            'What is one small leadership opportunity you can step into over the next 30 days?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-092',
    title: 'Exploring Career Mentoring and Coaching',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '24 hours (3 weeks)',
    shortDuration: '24 hours',
    estimatedWeeks: 3,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Great for peer-mentoring & community-lead training',
    courseUrl: 'https://www.open.edu/openlearn/work-skills',
    thumbnailUrl:
        'https://iad.microlink.io/lvMM3uI-PtCqN2KNtaE6tQV6BskaDDjXWRcFSGA9OohKyg8LMP4TyAr90UJP26dEMQlk5Vgen_k6bpkDNgnfkg.png',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can clearly distinguish between mentoring, coaching, and managing',
        topicsCovered:
            'Definitions of mentoring vs. coaching, roles, ethical boundaries',
        progressBoardLabel: 'Mentoring vs Coaching',
        discussionPrompt:
            'Have you ever had a mentor—and what question did they ask that stuck with you?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can ask powerful open-ended questions that help peers unlock solutions',
        topicsCovered:
            'Active questioning, challenging assumptions, goal-setting',
        progressBoardLabel: 'Powerful Questions',
        discussionPrompt:
            'Why is resisting the urge to give immediate advice often the most helpful move?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Practice a 10-minute peer coaching check-in and earn your OpenLearn badge',
        topicsCovered:
            'Structuring coaching sessions, feedback loops, badge assessment',
        progressBoardLabel: 'Coaching Badge Earned',
        discussionPrompt:
            'How did it feel to be on the listening end of a structured peer-coaching session?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-093',
    title: 'Accelerate Your Job Search with AI',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~6 hours (1-2 weeks)',
    shortDuration: '6 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Resume/cover-letter sprints + peer mock interview prep',
    courseUrl: 'https://grow.google/certificates',
    thumbnailUrl: 'https://grow.google/root/static/images/og-image.png',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can use AI thoughtfully to tailor resumes and spot transferable skills',
        topicsCovered:
            'Analyzing job descriptions, resume tailoring, transferable skills',
        progressBoardLabel: 'AI Resume Sprint',
        discussionPrompt:
            'How do you keep an AI-polished resume sounding authentically like your own voice?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Run a peer mock interview using AI-generated roleplay questions',
        topicsCovered:
            'Cover letters, LinkedIn outreach, AI mock interview prep',
        progressBoardLabel: 'Mock Interview',
        discussionPrompt:
            'Which interview question felt easiest to answer after practicing with a peer?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-094',
    title: 'People Management Essentials',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '<10 hours (2 weeks)',
    shortDuration: '10 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'New managers practicing 1:1s, feedback & team alignment',
    courseUrl: 'https://grow.google/certificates',
    thumbnailUrl: 'https://grow.google/root/static/images/og-image.png',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can run structured 1:1 check-ins and set clear team expectations',
        topicsCovered:
            'Transitioning to management, 1:1s, goal setting, delegation',
        progressBoardLabel: '1:1s & Expectations',
        discussionPrompt:
            'What makes a 1:1 meeting feel supportive rather than like a status interrogation?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can deliver constructive feedback using a supportive framework',
        topicsCovered:
            'Giving feedback, coaching underperformance, team morale, alignment',
        progressBoardLabel: 'Feedback & Alignment',
        discussionPrompt:
            'Think of a time you received helpful feedback—how was it delivered?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-095',
    title: 'English for IT 1',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '50 hours (6 weeks)',
    shortDuration: '50 hours',
    estimatedWeeks: 6,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Non-native English speakers preparing for global tech roles',
    courseUrl: 'https://www.netacad.com/',
    thumbnailUrl:
        'https://netacad.com/sfa-assets/images/png/landingBannerImage.png',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can confidently introduce my tech background and daily IT workflows',
        topicsCovered:
            'Workplace intros, IT roles, hardware/software vocab, tense usage',
        progressBoardLabel: 'IT Intro Vocab',
        discussionPrompt:
            'Which English tech term or acronym used to confuse you before this week?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can describe technical problems and troubleshooting steps clearly',
        topicsCovered:
            'Helpdesk scenarios, describing bugs, clarifying questions',
        progressBoardLabel: 'Troubleshooting Eng',
        discussionPrompt:
            'How can clearer phrasing reduce back-and-forth when explaining a bug?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can participate smoothly in daily standups and project status updates',
        topicsCovered:
            'Agile/team vocabulary, progress updates, polite disagreement',
        progressBoardLabel: 'Standup Fluency',
        discussionPrompt:
            'What phrase from this week feels most useful for your next team meeting?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can write clear, professional technical emails and ticket notes',
        topicsCovered:
            'Written tech communication, tone, summarizing issues, docs',
        progressBoardLabel: 'Tech Writing',
        discussionPrompt:
            'What makes a support ticket or Slack message easy to act on quickly?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'I can explain security, cloud, and networking concepts in plain English',
        topicsCovered:
            'Cross-domain IT vocab, explaining tech to non-tech stakeholders',
        progressBoardLabel: 'Explaining Tech',
        discussionPrompt:
            'Try explaining one technical concept you know in 2 simple sentences!',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Pass the English for IT 1 final assessment and earn your Cisco badge',
        topicsCovered:
            'Interview practice, comprehensive review, final badge exam',
        progressBoardLabel: 'English for IT Badge',
        discussionPrompt:
            'Looking back at Week 1, where do you feel the biggest jump in confidence?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-096',
    title: 'A2 English for Developers (Beta)',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'freeCodeCamp',
    shortProvider: 'freeCodeCamp',
    duration: '~100+ hours (6-8 weeks)',
    shortDuration: '6-8 weeks',
    estimatedWeeks: 8,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Interactive workplace English dialogues for junior devs',
    courseUrl: 'https://www.freecodecamp.org/learn/full-stack-developer-v9',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can introduce myself and discuss daily developer routines in English',
        topicsCovered:
            'Simple present/past, tech workplace greetings, daily tasks',
        progressBoardLabel: 'A2 Dev Intros',
        discussionPrompt:
            'What is one new developer phrase you felt comfortable saying out loud this week?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can ask for help and describe simple code issues to teammates',
        topicsCovered:
            'Question forms, basic bug descriptions, polite requests',
        progressBoardLabel: 'Asking for Help',
        discussionPrompt:
            'How does asking a clear question save time for both you and senior devs?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone: 'I can read and follow basic documentation and task tickets',
        topicsCovered:
            'Imperatives, instructions, ticket terminology, reading comprehension',
        progressBoardLabel: 'Reading Docs',
        discussionPrompt:
            'Which part of technical documentation feels easiest to scan now?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Complete the A2 dialogue milestones and claim your freeCodeCamp cert',
        topicsCovered:
            'Sprint check-ins, scheduling meetings, certification assessment',
        progressBoardLabel: 'A2 English Cert',
        discussionPrompt:
            'What conversation scenario do you want to practice next at the B1 level?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-097',
    title: 'B1 English for Developers (Beta)',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'freeCodeCamp',
    shortProvider: 'freeCodeCamp',
    duration: '~100+ hours (6-8 weeks)',
    shortDuration: '6-8 weeks',
    estimatedWeeks: 8,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Technical standups, code-review & interview English practice',
    courseUrl: 'https://www.freecodecamp.org/learn/full-stack-developer-v9',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can discuss technical architecture choices and project trade-offs',
        topicsCovered:
            'Comparing options, expressing opinions, software architecture vocab',
        progressBoardLabel: 'Tech Trade-offs',
        discussionPrompt:
            'How do you politely disagree with a teammate\'s technical approach in English?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can give constructive code-review comments in clear English',
        topicsCovered:
            'Code review etiquette, conditionals, suggesting improvements',
        progressBoardLabel: 'Code Reviews',
        discussionPrompt:
            'What makes a code review comment feel collaborative instead of critical?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can explain project timelines, blockers, and risks in standups',
        topicsCovered:
            'Present perfect, blockers, estimating work, risk phrasing',
        progressBoardLabel: 'Standup Blockers',
        discussionPrompt:
            'How do you communicate a delay early without sounding unprepared?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Complete the B1 developer interview dialogues and claim your cert',
        topicsCovered:
            'Behavioral/technical interview English, certification assessment',
        progressBoardLabel: 'B1 English Cert',
        discussionPrompt:
            'Which interview answer felt smoothest after practicing in English?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-098',
    title: 'Everyday English 1',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '48 hours (6 weeks)',
    shortDuration: '48 hours',
    estimatedWeeks: 6,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + statement',
    bestFor: 'Practical speaking, listening & writing for work/study',
    courseUrl: 'https://www.open.edu/openlearn/work-skills',
    thumbnailUrl:
        'https://iad.microlink.io/lvMM3uI-PtCqN2KNtaE6tQV6BskaDDjXWRcFSGA9OohKyg8LMP4TyAr90UJP26dEMQlk5Vgen_k6bpkDNgnfkg.png',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can handle everyday workplace introductions and active listening',
        topicsCovered:
            'Speaking/listening basics, workplace etiquette, small talk',
        progressBoardLabel: 'Everyday Speaking',
        discussionPrompt:
            'What situation in daily work makes you feel most—or least—confident speaking?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone: 'I can read workplace notices, forms, and emails accurately',
        topicsCovered:
            'Reading comprehension, skimming/scanning, formal vs. informal tone',
        progressBoardLabel: 'Workplace Reading',
        discussionPrompt:
            'How do you adjust your tone when emailing a manager versus a teammate?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can write clear short emails, notes, and structured paragraphs',
        topicsCovered:
            'Writing structure, punctuation, clarity, organizing ideas',
        progressBoardLabel: 'Clear Writing',
        discussionPrompt:
            'What single writing habit helped your short messages sound more natural?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Complete the final communication tasks and earn your OpenLearn statement',
        topicsCovered:
            'Presentations, summarizing ideas, final reflection, statement',
        progressBoardLabel: 'English Statement',
        discussionPrompt:
            'What is one real-life goal you feel better equipped to pursue now?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-099',
    title: 'Professional & Workplace Skills Track',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'IBM SkillsBuild',
    shortProvider: 'IBM SkillsBuild',
    duration: '3-10 hours (2 weeks)',
    shortDuration: '3-10 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Workplace collaboration, agile habits & career readiness',
    courseUrl: 'https://skillsbuild.org/learning-catalog',
    thumbnailUrl:
        'https://skillsbuild.org/api/social-image/2026/07/CourseCatalog_FB_LinkedIn.v3.jpg',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can apply agile collaboration habits and structured problem-solving',
        topicsCovered:
            'Agile mindset, teamwork, adaptability, workplace communication',
        progressBoardLabel: 'Agile Workplace',
        discussionPrompt:
            'Which agile habit (like short check-ins or retros) works best for personal goals?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the career-readiness activities and earn your IBM badge',
        topicsCovered:
            'Resume framing, continuous learning, professional digital badge',
        progressBoardLabel: 'Pro Skills Badge',
        discussionPrompt:
            'What professional strength have you been underplaying that you want to highlight?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-100',
    title: 'Audit Your AI Decisions',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'Coursera',
    shortProvider: 'Coursera',
    duration: '~2-4 hours (1 week)',
    shortDuration: '2-4 hours',
    estimatedWeeks: 1,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Critical thinking & decision hygiene when using AI at work',
    courseUrl: 'https://www.coursera.org/learn/audit-your-ai-decisions',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~audit-your-ai-decisions/XDP~COURSE!~audit-your-ai-decisions.jpeg',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can spot over-reliance on AI and apply a human-in-the-loop checklist',
        topicsCovered:
            'AI decision risks, verification habits, critical evaluation, audit checklist',
        progressBoardLabel: 'AI Decision Audit',
        discussionPrompt:
            'When did you last catch an AI tool sounding confident while being completely wrong?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-101',
    title: 'Internships and Other Work Experiences',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '24 hours (3-4 weeks)',
    shortDuration: '24 hours',
    estimatedWeeks: 4,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Early-career prep, portfolio framing & reflection milestones',
    courseUrl: 'https://www.open.edu/openlearn/work-skills',
    thumbnailUrl:
        'https://iad.microlink.io/lvMM3uI-PtCqN2KNtaE6tQV6BskaDDjXWRcFSGA9OohKyg8LMP4TyAr90UJP26dEMQlk5Vgen_k6bpkDNgnfkg.png',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.other,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can identify what I want from an internship or early-career experience',
        topicsCovered:
            'Types of work experience, setting learning goals, skills audit',
        progressBoardLabel: 'Experience Goals',
        discussionPrompt:
            'What skill do you most want to test in a real workplace before committing to a role?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can research opportunities, tailor applications, and network thoughtfully',
        topicsCovered:
            'Finding roles, CV/application prep, informational interviews',
        progressBoardLabel: 'Search & Apply',
        discussionPrompt:
            'What is one question you\'d love to ask someone already doing your target job?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Complete the reflection portfolio and earn your OpenLearn digital badge',
        topicsCovered:
            'Reflecting on experience, documenting outcomes, digital badge',
        progressBoardLabel: 'Work Exp Badge',
        discussionPrompt:
            'How can you turn even a short volunteer or cohort project into strong resume proof?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-102',
    title: 'Advancing Black Leadership',
    category: 'Soft Skills, Communication & Professional Development',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '24 hours (3-4 weeks)',
    shortDuration: '24 hours',
    estimatedWeeks: 4,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + statement',
    bestFor: 'Inclusive leadership development & peer empowerment',
    courseUrl: 'https://www.open.edu/openlearn/work-skills',
    thumbnailUrl:
        'https://iad.microlink.io/lvMM3uI-PtCqN2KNtaE6tQV6BskaDDjXWRcFSGA9OohKyg8LMP4TyAr90UJP26dEMQlk5Vgen_k6bpkDNgnfkg.png',
    journeyCategory: JourneyCategory.personalDevelopment,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can reflect on my leadership identity, values, and lived strengths',
        topicsCovered:
            'Leadership identity, representation, personal values, strengths',
        progressBoardLabel: 'Leadership Identity',
        discussionPrompt:
            'What personal value guides your decisions most when things get challenging?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can navigate workplace barriers and build supportive sponsor networks',
        topicsCovered:
            'Mentorship vs. sponsorship, navigating bias, allyship, resilience',
        progressBoardLabel: 'Networks & Voice',
        discussionPrompt:
            'Who is in your "personal board of directors" right now, and who do you want to add?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Draft your leadership growth roadmap and earn your OpenLearn statement',
        topicsCovered: 'Advocacy, leading with impact, action plan, statement',
        progressBoardLabel: 'Leadership Roadmap',
        discussionPrompt:
            'What bold career step will you take in the next 90 days with cohort support?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-103',
    title: 'Responsive Web Design Certification (v9)',
    category: 'Web Development & Programming',
    provider: 'freeCodeCamp',
    shortProvider: 'freeCodeCamp',
    duration: '~300 hours (6 weeks)',
    shortDuration: '300 hours',
    estimatedWeeks: 6,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: '5 required HTML/CSS projects + exam; top web-dev starter cohort',
    courseUrl: 'https://www.freecodecamp.org/learn/responsive-web-design-v9',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone: 'I can structure clean, semantic, and accessible HTML pages',
        topicsCovered:
            'Semantic HTML, forms, links, images, accessibility best practices',
        progressBoardLabel: 'Semantic HTML',
        discussionPrompt:
            'Why does semantic HTML matter just as much for screen-reader users as for SEO?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can style typography, color, and spacing using modern CSS',
        topicsCovered:
            'CSS selectors, box model, typography, custom properties, color',
        progressBoardLabel: 'CSS Styling',
        discussionPrompt:
            'Which visual design principle made the biggest difference in your layouts?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish two responsive layout projects using Flexbox and CSS Grid',
        topicsCovered:
            'Flexbox, CSS Grid, media queries, mobile-first responsive design',
        progressBoardLabel: 'Flexbox & Grid',
        discussionPrompt:
            'When do you find yourself reaching for Flexbox versus CSS Grid?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Finish the Product Landing Page / Portfolio projects and share screenshots',
        topicsCovered:
            'Complex layouts, CSS animations, transforms, visual polish',
        progressBoardLabel: 'Layout Projects',
        discussionPrompt:
            'What peer feedback helped you spot a usability issue you hadn\'t noticed?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Complete all 5 required Certification Projects and run accessibility checks',
        topicsCovered:
            'Final project polish, responsiveness testing, code review',
        progressBoardLabel: '5 Projects Done',
        discussionPrompt:
            'Which of your 5 projects best reflects your personal design taste, and why?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Pass the Responsive Web Design Certification exam and claim your cert',
        topicsCovered:
            'Exam prep, accessibility/layout review, certification exam',
        progressBoardLabel: 'RWD Cert Earned',
        discussionPrompt:
            'Now that you can build responsive pages from scratch, what will you design next?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-104',
    title: 'JavaScript Certification',
    category: 'Web Development & Programming',
    provider: 'freeCodeCamp',
    shortProvider: 'freeCodeCamp',
    duration: '~300 hours (6 weeks)',
    shortDuration: '300 hours',
    estimatedWeeks: 6,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Core JS algorithms, DOM & functional programming projects',
    courseUrl: 'https://www.freecodecamp.org/learn/full-stack-developer-v9',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can write clean JavaScript variables, functions, and control flow',
        topicsCovered:
            'JS syntax, variables, data types, loops, conditionals, functions',
        progressBoardLabel: 'JS Foundations',
        discussionPrompt:
            'What felt most different about JavaScript logic compared to what you expected?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can manipulate arrays, objects, and strings for algorithmic tasks',
        topicsCovered:
            'Arrays, objects, string methods, higher-order functions, debugging',
        progressBoardLabel: 'Data Structures',
        discussionPrompt:
            'Which array method (`map`, `filter`, `reduce`) felt like a superpower?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can make webpages interactive using DOM manipulation and events',
        topicsCovered:
            'DOM selection, event listeners, form validation, local storage',
        progressBoardLabel: 'Interactive DOM',
        discussionPrompt:
            'What was the most satisfying moment seeing your code change something on screen?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can fetch and display live data from external APIs using async JS',
        topicsCovered:
            'Promises, `async/await`, Fetch API, JSON, error handling',
        progressBoardLabel: 'Async & APIs',
        discussionPrompt:
            'What public API would be fun to build a mini weekend project around?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Finish all required Certification Projects and share your favorite build',
        topicsCovered: 'Capstone JS projects, edge-case testing, code cleanup',
        progressBoardLabel: 'JS Projects Done',
        discussionPrompt:
            'What bug took you the longest to fix, and what did it teach you?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Pass the JavaScript Certification exam and claim your freeCodeCamp cert',
        topicsCovered: 'Comprehensive JS review and certification exam',
        progressBoardLabel: 'JS Cert Earned',
        discussionPrompt:
            'How has learning JS changed how you look at interactive websites you use?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-105',
    title: 'Front-End Development Libraries Certification (v9)',
    category: 'Web Development & Programming',
    provider: 'freeCodeCamp',
    shortProvider: 'freeCodeCamp',
    duration: '~300 hours (6 weeks)',
    shortDuration: '300 hours',
    estimatedWeeks: 6,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor:
        'React, TypeScript & 5 projects (Currency Converter, Flashcard app)',
    courseUrl:
        'https://www.freecodecamp.org/learn/front-end-development-libraries-v9',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can build reusable React components with props using Vite',
        topicsCovered: 'React fundamentals, JSX, components, props, Vite setup',
        progressBoardLabel: 'React Basics',
        discussionPrompt:
            'Why does breaking a UI into reusable components make complex apps manageable?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the Currency Converter and Tic-Tac-Toe Game React projects',
        topicsCovered:
            'React state, hooks (`useState`, `useEffect`), routing, 2 projects',
        progressBoardLabel: 'Projects 1-2: React',
        discussionPrompt:
            'How did managing state in Tic-Tac-Toe test your grasp of React re-renders?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish the Photography Exhibit project using modern CSS libraries',
        topicsCovered: 'Performance, testing basics, CSS libraries/frameworks',
        progressBoardLabel: 'Project 3: Exhibit',
        discussionPrompt:
            'Do you prefer writing custom CSS or using utility/component libraries?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can write type-safe front-end code using TypeScript fundamentals',
        topicsCovered:
            'TypeScript types, interfaces, generics, React + TS patterns',
        progressBoardLabel: 'TypeScript Core',
        discussionPrompt:
            'Did TypeScript\'s strictness feel helpful, and when did it catch a real bug?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Finish the Flashcard Quiz App and Digital Pet Game projects',
        topicsCovered:
            'Complex state, TypeScript integration, final 2 certification projects',
        progressBoardLabel: 'Projects 4-5: TS Apps',
        discussionPrompt:
            'Which of your 5 front-end projects was the most fun to build and polish?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Pass the Front-End Libraries Certification exam and claim your cert',
        topicsCovered: 'Full front-end review and certification exam',
        progressBoardLabel: 'Front-End Cert',
        discussionPrompt:
            'What full-stack feature would you love to add to one of your React apps next?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-106',
    title: 'Back-End Development and APIs Certification (v9)',
    category: 'Web Development & Programming',
    provider: 'freeCodeCamp',
    shortProvider: 'freeCodeCamp',
    duration: '~300 hours (6 weeks)',
    shortDuration: '300 hours',
    estimatedWeeks: 6,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Node.js, Express, REST APIs, WebSockets & auth projects',
    courseUrl:
        'https://www.freecodecamp.org/learn/back-end-development-and-apis-v9',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'Finish the Prime Number Checker Module using Node.js and npm',
        topicsCovered:
            'Node.js runtime, event-driven architecture, core modules, npm',
        progressBoardLabel: 'Project 1: Node',
        discussionPrompt:
            'How does running JS on a server (Node.js) feel different from in a browser?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the Personal Profile App using Express and HTTP standards',
        topicsCovered:
            'HTTP request/response cycle, Express routing, middleware',
        progressBoardLabel: 'Project 2: Express',
        discussionPrompt:
            'What clicked for you about how routes and middleware work together?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish the Timestamp Microservice REST API and share your endpoints',
        topicsCovered:
            'REST API design, query/route params, JSON responses, error handling',
        progressBoardLabel: 'Project 3: REST API',
        discussionPrompt:
            'Why do clean, predictable API error messages matter for front-end teammates?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone: 'Finish the real-time Chat App using WebSockets',
        topicsCovered:
            'WebSockets, bidirectional real-time communication, event handling',
        progressBoardLabel: 'Project 4: Chat App',
        discussionPrompt:
            'What other real-world features (besides chat) rely on WebSockets?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Finish the Family Movie Watchlist API with security and authentication',
        topicsCovered:
            'Security/privacy best practices, authentication, final project',
        progressBoardLabel: 'Project 5: Auth API',
        discussionPrompt:
            'What security mistake is easiest for a beginner back-end dev to make?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Pass the Back-End Development & APIs exam and claim your cert',
        topicsCovered: 'Back-end review and certification exam',
        progressBoardLabel: 'Back-End Cert',
        discussionPrompt:
            'How do you now see front-end and back-end fitting together?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-107',
    title: 'Relational Databases Certification',
    category: 'Web Development & Programming',
    provider: 'freeCodeCamp',
    shortProvider: 'freeCodeCamp',
    duration: '~300 hours (6-8 weeks)',
    shortDuration: '300 hours',
    estimatedWeeks: 8,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'PostgreSQL, Bash & Git workflows with hands-on DB builds',
    courseUrl: 'https://www.freecodecamp.org/learn/full-stack-developer-v9',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can navigate Linux/Bash and build scripts for developer workflows',
        topicsCovered:
            'Bash commands, shell scripting, file permissions, environment setup',
        progressBoardLabel: 'Bash Scripting',
        discussionPrompt:
            'What CLI command saved you the most clicks once you learned it?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone: 'Finish the Celestial Bodies Database project in PostgreSQL',
        topicsCovered:
            'PostgreSQL setup, tables, primary/foreign keys, relationships',
        progressBoardLabel: 'Project 1: Celestial DB',
        discussionPrompt:
            'Why are foreign keys essential for keeping relational data consistent?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish the World Cup Database project combining Bash and SQL',
        topicsCovered:
            'Automated CSV-to-SQL ingestion with Bash scripts, complex queries',
        progressBoardLabel: 'Project 2: World Cup',
        discussionPrompt:
            'How did automating data insertion with Bash feel compared to manual SQL?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone: 'Finish the Salon Appointment Scheduler interactive CLI app',
        topicsCovered:
            'Interactive Bash + PostgreSQL app, transactions, user input',
        progressBoardLabel: 'Project 3: Salon App',
        discussionPrompt:
            'What edge cases did you have to handle when taking live terminal input?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Finish the Periodic Table & Number Guessing Game Git/SQL projects',
        topicsCovered:
            'Git branching/commits, database queries, final 2 projects',
        progressBoardLabel: 'Projects 4-5 Done',
        discussionPrompt:
            'How did using Git alongside database scripts improve your workflow?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Pass the Relational Databases exam and claim your freeCodeCamp cert',
        topicsCovered: 'PostgreSQL/Bash/Git review and certification exam',
        progressBoardLabel: 'DB Cert Earned',
        discussionPrompt:
            'Which of the 5 database projects taught you the most about data modeling?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-108',
    title: 'Foundational C# with Microsoft Certification',
    category: 'Web Development & Programming',
    provider: 'freeCodeCamp + Microsoft',
    shortProvider: 'freeCodeCamp + Microsoft',
    duration: '~35 hours (5 weeks)',
    shortDuration: '35 hours',
    estimatedWeeks: 5,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor:
        'Well-scoped C#/.NET cohort with clear Microsoft trophy milestones',
    courseUrl:
        'https://www.freecodecamp.org/learn/front-end-development-libraries-v9',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can write and run basic C# console apps with strong typing',
        topicsCovered:
            'C# syntax, variables, string interpolation, basic operations',
        progressBoardLabel: 'C# Basics',
        discussionPrompt:
            'Coming to a strongly typed language like C#, what feels safer?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can use conditional logic, arrays, and `foreach` loops in C#',
        topicsCovered:
            'Boolean expressions, `if/else`, arrays, `foreach`, readable conventions',
        progressBoardLabel: 'Logic & Loops',
        discussionPrompt:
            'How does writing clean, readable code save time a week later?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can debug C# applications and handle exceptions gracefully',
        topicsCovered:
            'Variable scope, `switch`, `for/while` loops, exception handling',
        progressBoardLabel: 'Debugging C#',
        discussionPrompt:
            'What debugging habit helped you track down an error fastest this week?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone: 'I can build modular C# methods and mini console projects',
        topicsCovered:
            'Creating methods, parameters, return values, guided console challenges',
        progressBoardLabel: 'C# Methods',
        discussionPrompt:
            'Which guided challenge made you feel like you were "thinking in C#"?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Pass the Foundational C# exam and claim your Microsoft certification',
        topicsCovered:
            'Exam prep, Microsoft Learn trophy verification, certification exam',
        progressBoardLabel: 'C# Cert Earned',
        discussionPrompt:
            'Where do you want to take C# next—web APIs (.NET), enterprise, or games?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-109',
    title: 'JavaScript Essentials 1',
    category: 'Web Development & Programming',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '40 hours (5 weeks)',
    shortDuration: '40 hours',
    estimatedWeeks: 5,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Structured 6-module JS path aligned to JSE certification',
    courseUrl: 'https://www.netacad.com/courses/javascript-essentials-1',
    thumbnailUrl:
        'https://www.netacad.com/p/ff9e491c-49be-4734-803e-a79e6e83dab1/f836b526-246a-4d89-bcd0-ecbf62ffa5c0/image.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can set up a JS environment and work with variables and type casting',
        topicsCovered:
            'Modules 1-2: Intro to JS, variables, data types, type casting',
        progressBoardLabel: 'JS Setup & Types',
        discussionPrompt:
            'Why do subtle type-coercion bugs happen in JS, and how can you avoid them?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can build interactive scripts using operators and user input',
        topicsCovered:
            'Module 3: Arithmetic/logical/comparison operators, user interaction',
        progressBoardLabel: 'Operators & Input',
        discussionPrompt:
            'What small interactive tool could you build with just this week\'s skills?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone: 'I can control program flow using conditionals and loops',
        topicsCovered:
            'Module 4: `if/else`, `switch`, `for`, `while`, loop control',
        progressBoardLabel: 'Control Flow',
        discussionPrompt:
            'When do you find a `while` loop more natural than a `for` loop?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone: 'I can write modular functions and debug runtime exceptions',
        topicsCovered:
            'Modules 5-6: Functions, callbacks, errors, exceptions, debugging',
        progressBoardLabel: 'Functions & Errors',
        discussionPrompt:
            'How does reading an error stack trace calmly change your debugging speed?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone: 'Pass the JSE1 Final Test and earn your Cisco digital badge',
        topicsCovered:
            'Comprehensive review and JSE1 Final Test (aligned to JSE)',
        progressBoardLabel: 'JSE1 Badge Earned',
        discussionPrompt:
            'What topic do you feel most confident teaching to a brand-new coder?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-110',
    title: 'JavaScript Essentials 2',
    category: 'Web Development & Programming',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '~50 hours (6 weeks)',
    shortDuration: '50 hours',
    estimatedWeeks: 6,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'OOP, async JS & JSA certification prep',
    courseUrl: 'https://www.netacad.com/courses/javascript-essentials-2',
    thumbnailUrl:
        'https://www.netacad.com/p/ff9e491c-49be-4734-803e-a79e6e83dab1/c59fbbf9-2cfa-49d1-b995-33001c1ecda5/image.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can model real-world entities using classless JS objects and prototypes',
        topicsCovered:
            'Module 1: Classless objects, literals, properties, methods, references',
        progressBoardLabel: 'JS Objects',
        discussionPrompt:
            'How do object references in JavaScript trip up beginners?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can build reusable classes with inheritance, getters, and setters',
        topicsCovered:
            'Module 2: Classes, constructors, inheritance, static methods',
        progressBoardLabel: 'JS Classes & OOP',
        discussionPrompt:
            'When does using a ES6 `class` make your code cleaner than plain objects?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can leverage built-in JS objects (`Map`, `Set`, `JSON`, `RegExp`)',
        topicsCovered:
            'Module 3: Built-in objects, JSON serialization, `Set`, `Map`, regex',
        progressBoardLabel: 'Built-In Objects',
        discussionPrompt:
            'Which built-in structure (`Set` or `Map`) solves a problem you used arrays for?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can write clean asynchronous JavaScript using Promises and `async/await`',
        topicsCovered:
            'Module 4: Advanced functions, closures, callbacks, Promises, `async/await`',
        progressBoardLabel: 'Async JS',
        discussionPrompt:
            'How does `async/await` make asynchronous code read almost like synchronous code?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone: 'Pass the JSE2 Final Test and earn your Cisco digital badge',
        topicsCovered:
            'Full OOP & async review, JSE2 Final Test (aligned to JSA)',
        progressBoardLabel: 'JSE2 Badge Earned',
        discussionPrompt:
            'What was the toughest intermediate JS concept that finally clicked?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-111',
    title: 'CS50x: Introduction to Computer Science',
    category: 'Web Development & Programming',
    provider: 'Harvard CS50',
    shortProvider: 'Harvard CS50',
    duration: '~10-12 weeks (8 weeks)',
    shortDuration: '10-12 weeks',
    estimatedWeeks: 12,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + CS50 cert',
    bestFor: 'Iconic C, Python, SQL, HTML/CSS/JS problem sets + final project',
    courseUrl: 'https://cs50.harvard.edu/x/courses/',
    thumbnailUrl: 'https://cs50.harvard.edu/x/2026/assets/sanders.jpg',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone: 'Finish Scratch & C basics (Weeks 0-1 problem sets)',
        topicsCovered:
            'Computational thinking, Scratch, C syntax, loops, conditionals',
        progressBoardLabel: 'CS50 Wk 0-1',
        discussionPrompt:
            'How did starting in Scratch help visualize loops and conditionals before C?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone: 'Finish Arrays & Algorithms problem sets in C (Weeks 2-3)',
        topicsCovered:
            'Arrays, strings, cryptography, searching/sorting, Big-O notation',
        progressBoardLabel: 'CS50 Wk 2-3',
        discussionPrompt:
            'What clicked about Big-O efficiency when comparing linear vs. binary search?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone: 'Finish Memory & Data Structures problem sets (Weeks 4-5)',
        topicsCovered:
            'Pointers, dynamic memory (`malloc`), linked lists, hash tables, tries',
        progressBoardLabel: 'CS50 Wk 4-5',
        discussionPrompt:
            'How did learning pointers in C change how you picture computer memory?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone: 'Finish Python & SQL problem sets (Weeks 6-7)',
        topicsCovered:
            'Migrating from C to Python, relational databases, SQL queries',
        progressBoardLabel: 'CS50 Wk 6-7',
        discussionPrompt:
            'How liberating did Python feel after spending 4 weeks managing memory in C?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Finish HTML/CSS/JS & Flask web app problem sets (Weeks 8-9)',
        topicsCovered:
            'HTTP, HTML, CSS, JavaScript, Python Flask web framework',
        progressBoardLabel: 'CS50 Wk 8-9',
        discussionPrompt:
            'What was the coolest dynamic feature you built in your Flask web app?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone: 'Scope and build the core MVP of your CS50x Final Project',
        topicsCovered:
            'Final project proposal, architecture, core feature implementation',
        progressBoardLabel: 'Project MVP',
        discussionPrompt:
            'What problem does your final project solve, and how did you scope it?',
      ),
      CourseWeekBreakdown(
        weekNumber: 7,
        weekLabel: 'Week 7',
        milestone:
            'Polish your Final Project, record a 2-minute demo, and test edge cases',
        topicsCovered:
            'Debugging, UI polish, README documentation, demo video recording',
        progressBoardLabel: 'Project Demo Ready',
        discussionPrompt:
            'What feedback from a cohort peer improved your final project before submission?',
      ),
      CourseWeekBreakdown(
        weekNumber: 8,
        weekLabel: 'Week 8',
        milestone:
            'Submit your CS50x Final Project and claim your free CS50 certificate',
        topicsCovered:
            'Final submission, cohort demo day, free CS50x certificate',
        progressBoardLabel: 'CS50x Cert Earned',
        discussionPrompt:
            'Looking back from Scratch to a full web app, what are you proudest of?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-112',
    title: 'CS50\'s Web Programming with Python and JavaScript',
    category: 'Web Development & Programming',
    provider: 'Harvard CS50',
    shortProvider: 'Harvard CS50',
    duration: '~12 weeks (8 weeks)',
    shortDuration: '12 weeks',
    estimatedWeeks: 12,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + CS50 cert',
    bestFor: 'Django, SQL, JS & CI/CD projects for full-stack cohorts',
    courseUrl: 'https://cs50.harvard.edu/x/courses/',
    thumbnailUrl: 'https://cs50.harvard.edu/x/2026/assets/sanders.jpg',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone: 'Finish Project 0 (Search) using HTML, CSS, and Sass',
        topicsCovered: 'HTML5, CSS3, Flexbox/Grid, Sass, Git version control',
        progressBoardLabel: 'Project 0: Search',
        discussionPrompt:
            'What CSS layout trick helped you recreate a clean search interface?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone: 'Finish Project 1 (Wiki) using Python and Django',
        topicsCovered:
            'Python, Django routes, templates, Markdown-to-HTML conversion',
        progressBoardLabel: 'Project 1: Wiki',
        discussionPrompt:
            'How does Django\'s template inheritance keep large websites DRY?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone: 'Finish Project 2 (Commerce) with Django Models and SQLite',
        topicsCovered: 'Django ORM, SQL models, migrations, user auth, forms',
        progressBoardLabel: 'Project 2: Commerce',
        discussionPrompt:
            'Why is letting an ORM handle SQL migrations so helpful for evolving schemas?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone: 'Finish Project 3 (Mail) as a single-page JS application',
        topicsCovered:
            'JavaScript DOM, Fetch API, async single-page app architecture',
        progressBoardLabel: 'Project 3: Mail SPA',
        discussionPrompt:
            'What was hardest about updating the UI dynamically without full page reloads?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Finish Project 4 (Network) with pagination, likes, and tests',
        topicsCovered:
            'React/JS UI, API endpoints, pagination, unit testing, CI/CD',
        progressBoardLabel: 'Project 4: Network',
        discussionPrompt:
            'How did writing automated tests give you confidence to refactor your code?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Design and build the back-end models & APIs for your Capstone',
        topicsCovered:
            'Capstone proposal, Django models, API design, mobile responsiveness',
        progressBoardLabel: 'Capstone Backend',
        discussionPrompt:
            'What real-world user flow is at the heart of your CS50W capstone?',
      ),
      CourseWeekBreakdown(
        weekNumber: 7,
        weekLabel: 'Week 7',
        milestone:
            'Build the interactive front-end and deploy/test your Capstone',
        topicsCovered:
            'Front-end polish, security checks, deployment/scalability basics',
        progressBoardLabel: 'Capstone Polish',
        discussionPrompt:
            'What unexpected bug did testing on mobile viewports reveal?',
      ),
      CourseWeekBreakdown(
        weekNumber: 8,
        weekLabel: 'Week 8',
        milestone:
            'Submit your CS50W Final Project and claim your free CS50 certificate',
        topicsCovered:
            'Demo video, final submission, cohort showcase, CS50W certificate',
        progressBoardLabel: 'CS50W Cert Earned',
        discussionPrompt:
            'Which project in CS50W stretched your full-stack skills the most?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-113',
    title: 'CS50\'s Introduction to Programming with Scratch',
    category: 'Web Development & Programming',
    provider: 'Harvard CS50',
    shortProvider: 'Harvard CS50',
    duration: '~3 weeks (3 weeks)',
    shortDuration: '3 weeks',
    estimatedWeeks: 3,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + CS50 cert',
    bestFor: 'Absolute-beginner logic & game-building warm-up',
    courseUrl: 'https://cs50.harvard.edu/x/courses/',
    thumbnailUrl: 'https://cs50.harvard.edu/x/2026/assets/sanders.jpg',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'Build an interactive animation using sprites, events, and loops',
        topicsCovered: 'Functions, events, values, conditions, loops, sprites',
        progressBoardLabel: 'Scratch Basics',
        discussionPrompt:
            'How did building a visual story make programming logic feel less abstract?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Build a mini-game using variables, clones, and custom blocks',
        topicsCovered:
            'Variables, abstraction/custom blocks, collision detection, clones',
        progressBoardLabel: 'Mini-Game Built',
        discussionPrompt:
            'What small gameplay tweak made your mini-game noticeably more fun?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Submit your Scratch Final Project and claim your free CS50 certificate',
        topicsCovered:
            'Final game/story project, peer playtesting, CS50 certificate',
        progressBoardLabel: 'Scratch Cert Earned',
        discussionPrompt:
            'What text-based language (Python or JS) do you feel ready to tackle next?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-114',
    title: 'CS50\'s Introduction to Game Development (CS50 2D)',
    category: 'Web Development & Programming',
    provider: 'Harvard CS50',
    shortProvider: 'Harvard CS50',
    duration: '~12 weeks (6-8 weeks)',
    shortDuration: '12 weeks',
    estimatedWeeks: 12,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + CS50 cert',
    bestFor: 'Fun cohort building classic 2D games (Lua / LOVE 2D)',
    courseUrl: 'https://cs50.harvard.edu/x/courses/',
    thumbnailUrl: 'https://cs50.harvard.edu/x/2026/assets/sanders.jpg',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone: 'Build Pong & Flappy Bird using Lua and LOVE 2D',
        topicsCovered:
            'Game loops, delta time, Lua basics, LOVE 2D, collision detection',
        progressBoardLabel: 'Pong & Flappy Bird',
        discussionPrompt:
            'How does thinking in "frames per second" differ from standard app logic?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Build Breakout & Match 3 with sprite sheets and particle effects',
        topicsCovered:
            'State machines, sprite sheets, procedural levels, particle systems',
        progressBoardLabel: 'Breakout & Match 3',
        discussionPrompt:
            'Why are state machines so essential for keeping game menus and play clean?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Build Super Mario Bros. & Legend of Zelda with tilemaps and AI',
        topicsCovered:
            'Tilemaps, 2D physics/gravity, camera scrolling, enemy AI',
        progressBoardLabel: 'Mario & Zelda',
        discussionPrompt:
            'What tiny physics detail (like jump feel) makes a platformer feel responsive?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Build Angry Birds & Pokemon using Box2D physics and turn-based state',
        topicsCovered: 'Box2D physics engine, turn-based RPG state stacks, GUI',
        progressBoardLabel: 'Angry Birds & RPG',
        discussionPrompt:
            'How did using a physics engine compare to coding collisions by hand?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Explore 3D graphics/Unity (Helicopter & Dreadhalls) and design Final Game',
        topicsCovered:
            '3D coordinates, Unity basics, final game design document',
        progressBoardLabel: '3D & Game Design',
        discussionPrompt:
            'What core mechanic makes your final game idea unique and replayable?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Submit your playable Final Game and claim your free CS50 certificate',
        topicsCovered:
            'Playtesting with peers, polish, demo submission, CS50 certificate',
        progressBoardLabel: 'CS50G Cert Earned',
        discussionPrompt:
            'What did watching a cohort peer playtest your game reveal immediately?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-115',
    title: 'GitHub Foundations (Part 1 of 2)',
    category: 'Web Development & Programming',
    provider: 'Microsoft Learn',
    shortProvider: 'Microsoft Learn',
    duration: '~4 hours (2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Repos, branches, PRs, Codespaces & GitHub Copilot basics',
    courseUrl:
        'https://learn.microsoft.com/en-us/training/paths/github-foundations/',
    thumbnailUrl:
        'https://learn.microsoft.com/training/achievements/8-learn-continuous-integration-with-github-actions-social.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can manage repositories, branches, commits, and pull requests on GitHub',
        topicsCovered:
            'Intro to Git & GitHub, repos, branches, commits, issues, PRs',
        progressBoardLabel: 'Git & PRs',
        discussionPrompt:
            'Why is creating a feature branch and PR safer than committing straight to `main`?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can use GitHub Codespaces, Copilot basics, and code scanning',
        topicsCovered:
            'GitHub products, Codespaces, CodeQL scanning, GitHub Copilot intro',
        progressBoardLabel: 'Codespaces & Badge',
        discussionPrompt:
            'How could GitHub tools make working on a future FinishX group project smoother?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-116',
    title: 'GitHub Foundations (Part 2 of 2)',
    category: 'Web Development & Programming',
    provider: 'Microsoft Learn',
    shortProvider: 'Microsoft Learn',
    duration: '~5 hours (2 weeks)',
    shortDuration: '5 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Open-source contributions, InnerSource & repo security',
    courseUrl:
        'https://learn.microsoft.com/en-us/training/paths/github-foundations-2/',
    thumbnailUrl:
        'https://learn.microsoft.com/training/achievements/8-learn-continuous-integration-with-github-actions-social.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'Fork an open-source repo and practice creating a clean Pull Request',
        topicsCovered:
            'Contributing to open source, InnerSource, repository security',
        progressBoardLabel: 'Open Source PR',
        discussionPrompt:
            'What makes an open-source Pull Request easy for a maintainer to accept?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Set up Copilot in VS Code, manage GitHub orgs, and earn your badge',
        topicsCovered:
            'GitHub admin/auth, repo history search, Copilot in VS Code, badge',
        progressBoardLabel: 'GitHub Pt 2 Badge',
        discussionPrompt:
            'Where did GitHub Copilot save you time—and where did you still double-check it?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-117',
    title: 'HTML Module',
    category: 'Web Development & Programming',
    provider: 'IBM SkillsBuild',
    shortProvider: 'IBM SkillsBuild',
    duration: '1-3 hours (1 week)',
    shortDuration: '1-3 hours',
    estimatedWeeks: 1,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Quick 1-week starter building a personal HTML resume page',
    courseUrl: 'https://skillsbuild.org/learning-catalog',
    thumbnailUrl:
        'https://skillsbuild.org/api/social-image/2026/07/CourseCatalog_FB_LinkedIn.v3.jpg',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'Build a semantic personal HTML resume webpage and earn your IBM badge',
        topicsCovered:
            'HTML tags, semantic elements, interactive elements, resume page',
        progressBoardLabel: 'HTML Resume Badge',
        discussionPrompt:
            'How does semantic structure help both accessibility and future CSS styling?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-118',
    title: 'Web Development Fundamentals',
    category: 'Web Development & Programming',
    provider: 'IBM SkillsBuild',
    shortProvider: 'IBM SkillsBuild',
    duration: '3-10 hours (2 weeks)',
    shortDuration: '3-10 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Full-stack overview, CLI navigation & Git version control',
    courseUrl: 'https://skillsbuild.org/learning-catalog',
    thumbnailUrl:
        'https://skillsbuild.org/api/social-image/2026/07/CourseCatalog_FB_LinkedIn.v3.jpg',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can navigate files via CLI and track code changes with Git',
        topicsCovered:
            'Software engineering in web dev, CLI commands, Git version control',
        progressBoardLabel: 'CLI & Git Setup',
        discussionPrompt:
            'What felt empowering about managing files from the command line?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Set up a full-stack dev environment and earn your IBM SkillsBuild badge',
        topicsCovered:
            'Full-stack components, dev environment setup, badge assessment',
        progressBoardLabel: 'Web Dev Badge',
        discussionPrompt:
            'Which layer of the web stack (front-end, back-end, or DB) intrigues you most?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-119',
    title: 'The Odin Project - freeCodeCamp Remix',
    category: 'Web Development & Programming',
    provider: 'freeCodeCamp / TOP',
    shortProvider: 'freeCodeCamp / TOP',
    duration: '~6-8 weeks',
    shortDuration: '6-8 weeks',
    estimatedWeeks: 8,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free (no cert)',
    bestFor: 'Project-based full-stack curriculum for self-directed cohorts',
    courseUrl: 'https://www.freecodecamp.org/learn/data-analysis-with-python',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone: 'Set up Git/VS Code and build the Recipes HTML/CSS project',
        topicsCovered:
            'Dev environment, Git basics, HTML/CSS foundations, Recipes project',
        progressBoardLabel: 'TOP: Recipes',
        discussionPrompt:
            'How did setting up your own local environment feel compared to browser editors?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone: 'Finish the Landing Page & Rock-Paper-Scissors JS projects',
        topicsCovered:
            'Flexbox layouts, JS fundamentals, DOM manipulation, problem solving',
        progressBoardLabel: 'TOP: Landing & RPS',
        discussionPrompt:
            'How did pseudocode help you plan Rock-Paper-Scissors before coding?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish the Etch-a-Sketch & Calculator interactive JS projects',
        topicsCovered: 'Event handling, Grid DOM generation, state management',
        progressBoardLabel: 'TOP: Calculator',
        discussionPrompt:
            'What edge case in the Calculator project gave you the best debugging workout?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Build an Intermediate HTML/CSS Dashboard and Tic-Tac-Toe modular app',
        topicsCovered: 'CSS Grid, forms, factory functions, module pattern',
        progressBoardLabel: 'TOP: Modular JS',
        discussionPrompt:
            'Why does keeping game logic separate from DOM display code keep apps cleaner?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Build a Weather App using async APIs and Webpack/Vite bundling',
        topicsCovered:
            'Async/await, APIs, bundlers, JSON handling, error states',
        progressBoardLabel: 'TOP: Weather App',
        discussionPrompt:
            'How did handling slow or failed API responses improve your app\'s UX?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Build a Full-Stack Mini-Project and share your GitHub portfolio',
        topicsCovered:
            'Full-stack integration, deployment, GitHub portfolio polish',
        progressBoardLabel: 'TOP Portfolio',
        discussionPrompt:
            'Looking back at these 6 weeks, what project are you proudest to demo?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-120',
    title: 'Certified Full-Stack Developer Curriculum (Capstone Track)',
    category: 'Web Development & Programming',
    provider: 'freeCodeCamp',
    shortProvider: 'freeCodeCamp',
    duration: 'Multi-month (8 weeks/part)',
    shortDuration: '8 weeks',
    estimatedWeeks: 8,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Umbrella track chaining items #103-#107 into sequential cohorts',
    courseUrl: 'https://www.freecodecamp.org/learn/full-stack-developer-v9',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'Complete Front-End HTML/CSS/JS review and map your capstone app',
        topicsCovered:
            'HTML, CSS, JS synthesis, scoping a full-stack capstone project',
        progressBoardLabel: 'Capstone Scope',
        discussionPrompt:
            'What problem will your full-stack capstone solve for a real user?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Build your responsive React/TypeScript front-end UI components',
        topicsCovered:
            'React, TypeScript, routing, state management, responsive UI',
        progressBoardLabel: 'Capstone UI',
        discussionPrompt:
            'How did designing the front-end first clarify what API endpoints you need?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Design and migrate your PostgreSQL relational database schema',
        topicsCovered: 'PostgreSQL schema, relations, indexing, seed data',
        progressBoardLabel: 'Capstone DB',
        discussionPrompt:
            'What relationship in your database schema required the most thought?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Build RESTful APIs and user authentication in Node.js/Express',
        topicsCovered:
            'Node.js, Express, REST endpoints, auth, input validation',
        progressBoardLabel: 'Capstone API',
        discussionPrompt:
            'How did you test your API endpoints before connecting them to the UI?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone: 'Connect front-end to back-end and write end-to-end tests',
        topicsCovered:
            'Full-stack integration, error handling, automated tests',
        progressBoardLabel: 'Full-Stack Wired',
        discussionPrompt:
            'What was the best moment when your UI saved real data to your database?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Pass the Certified Full-Stack Developer Exam and claim your credential',
        topicsCovered:
            'Security review, deployment, Full-Stack Certification Exam',
        progressBoardLabel: 'Full-Stack Cert',
        discussionPrompt:
            'What next step—freelancing, open source, or job hunting—feels closest now?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-121',
    title: 'Google Project Management Professional Certificate',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~6 months (8 weeks/track)',
    shortDuration: '6 months',
    estimatedWeeks: 8,
    level: 'Beginner',
    costTier: 'Paid w/ Financial Aid',
    costDetails: 'Paid w/ financial aid (courses auditable)',
    bestFor:
        'Modular 6-cohort series (Foundations, Initiation, Agile, Capstone)',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-project-management',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-project-management/XDP~SPECIALIZATION!~google-project-management.jpeg',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.coursera,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand project management roles, lifecycles, and org structures',
        topicsCovered:
            'Course 1: Foundations of PM, project lifecycles, organizational culture',
        progressBoardLabel: 'PM Foundations',
        discussionPrompt:
            'Which PM soft skill—communication, organization, or adaptability—is your strongest asset?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Draft a complete Project Charter with SMART goals and stakeholder RACI',
        topicsCovered:
            'Course 2: Project Initiation, SMART goals, scope, RACI charts, charters',
        progressBoardLabel: 'Project Charter',
        discussionPrompt:
            'Why does getting a Project Charter signed off early prevent scope creep later?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Build a Work Breakdown Structure (WBS), Gantt chart, and risk register',
        topicsCovered:
            'Course 3: Project Planning, WBS, critical path, budgeting, risk plans',
        progressBoardLabel: 'WBS & Risk Plan',
        discussionPrompt:
            'What hidden risk do teams most often forget to put in their risk register?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can track project execution, manage scope changes, and run retros',
        topicsCovered:
            'Course 4: Project Execution, tracking KPIs, quality, retrospectives',
        progressBoardLabel: 'Execution & KPIs',
        discussionPrompt:
            'How do you deliver bad timeline news to a stakeholder while keeping trust?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'I can facilitate Scrum ceremonies, sprints, and Kanban boards',
        topicsCovered:
            'Course 5: Agile Project Management, Scrum roles, user stories, Kanban',
        progressBoardLabel: 'Agile & Scrum',
        discussionPrompt:
            'Where do Scrum sprints work brilliantly, and where do they feel forced?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Complete the Capstone Project artifacts and practice PM interview stories',
        topicsCovered:
            'Course 6: Applying PM in the Real World, capstone portfolio, interviews',
        progressBoardLabel: 'PM Capstone Done',
        discussionPrompt:
            'Which PM artifact from your capstone are you proudest to share?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-122',
    title: 'Google Agile Essentials',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '<10 hours (2 weeks)',
    shortDuration: '10 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Sprint planning, Scrum ceremonies & retrospectives in 2 weeks',
    courseUrl: 'https://grow.google/certificates',
    thumbnailUrl: 'https://grow.google/root/static/images/og-image.png',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain Agile values, Scrum roles, and how to write clear user stories',
        topicsCovered:
            'Agile manifesto, Scrum vs. Kanban, product backlogs, user stories',
        progressBoardLabel: 'Agile Core',
        discussionPrompt:
            'How could writing smaller "user stories" help you tackle personal projects?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Run a mock sprint planning & retrospective with your FinishX cohort',
        topicsCovered:
            'Sprint planning, daily standups, sprint reviews, retrospectives',
        progressBoardLabel: 'Sprint & Retro',
        discussionPrompt:
            'What is one thing from this week you\'d bring into a cohort retrospective?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-123',
    title: 'Project Management: The Start of the Project Journey',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '~10-15 hours (3 weeks)',
    shortDuration: '10-15 hours',
    estimatedWeeks: 3,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + statement',
    bestFor: 'Feasibility studies, risk, project lifecycles & Agile vs. phased',
    courseUrl:
        'https://www.open.edu/openlearn/money-business/leadership-management/project-management-the-start-the-project-journey/content-section-0',
    thumbnailUrl:
        'https://api.microlink.io/?url=https%3A%2F%2Fwww.open.edu%2Fopenlearn%2Fmoney-business%2Fleadership-management%2Fproject-management-the-start-the-project-journey%2Fcontent-section-0&screenshot=true&meta=false&embed=screenshot.url',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can define a project clearly and run a basic feasibility check',
        topicsCovered:
            'What makes a project, technical/financial feasibility, key questions',
        progressBoardLabel: 'Feasibility',
        discussionPrompt:
            'Think of a stalled project—was the root cause technical, financial, or unclear scope?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can map project lifecycles and compare phased vs. Agile approaches',
        topicsCovered:
            'Project lifecycles, risk and uncertainty, phased vs. iterative/Agile',
        progressBoardLabel: 'Lifecycles & Risk',
        discussionPrompt:
            'When does a structured phased plan work better than a flexible Agile approach?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Complete the PM role activities and earn your OpenLearn Statement',
        topicsCovered:
            'Project manager responsibilities, promoting success, course wrap-up',
        progressBoardLabel: 'PM Statement Earned',
        discussionPrompt:
            'What PM habit from this course can you apply to your own FinishX goals?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-124',
    title: 'Google IT Support Professional Certificate',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~6 months (8 weeks/track)',
    shortDuration: '6 months',
    estimatedWeeks: 8,
    level: 'Beginner',
    costTier: 'Paid w/ Financial Aid',
    costDetails: 'Paid w/ financial aid (courses auditable)',
    bestFor: 'Troubleshooting, networking, OS & sysadmin for entry-level IT',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-it-support',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-it-support/XDP~SPECIALIZATION!~google-it-support.jpeg',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand binary, computer hardware, OS basics, and helpdesk skills',
        topicsCovered:
            'Course 1: Technical Support Fundamentals, hardware, OS, troubleshooting',
        progressBoardLabel: 'IT Support Core',
        discussionPrompt:
            'What was the most useful troubleshooting mindset tip from Course 1?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can explain TCP/IP, DNS, DHCP, and troubleshoot network connectivity',
        topicsCovered:
            'Course 2: The Bits and Bytes of Computer Networking, TCP/IP, DNS, cloud',
        progressBoardLabel: 'IT Networking',
        discussionPrompt:
            'How does understanding DNS help you diagnose "the internet is down" faster?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can manage users, permissions, and software in Windows and Linux',
        topicsCovered:
            'Course 3: Operating Systems and You, PowerShell, Bash, permissions',
        progressBoardLabel: 'OS Power User',
        discussionPrompt:
            'Which command-line skill felt most empowering once you mastered it?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can administer directory services, backups, and cloud infrastructure',
        topicsCovered:
            'Course 4: System Administration & IT Infrastructure, Active Directory, backups',
        progressBoardLabel: 'SysAdmin & Cloud',
        discussionPrompt:
            'Why is testing your backups just as important as taking them?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'I can apply encryption, authentication, and defense-in-depth in IT support',
        topicsCovered:
            'Course 5: IT Security, cryptography, AAA, network hardening, AI prep',
        progressBoardLabel: 'IT Security Done',
        discussionPrompt:
            'What is the #1 security habit every IT support specialist should teach users?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-125',
    title: 'Computer Hardware Basics',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '6 hours (2 weeks)',
    shortDuration: '6 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'PC components, laptops & mobile hardware essentials',
    courseUrl: 'https://www.netacad.com/',
    thumbnailUrl:
        'https://netacad.com/sfa-assets/images/png/landingBannerImage.png',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can identify core PC components and explain how they work together',
        topicsCovered:
            'Motherboards, CPUs, RAM, storage, power supplies, cooling',
        progressBoardLabel: 'PC Components',
        discussionPrompt:
            'Which hardware component\'s role finally made complete sense to you this week?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Pass the Computer Hardware assessment and earn your Cisco digital badge',
        topicsCovered:
            'Laptops, mobile devices, peripherals, basic troubleshooting, badge',
        progressBoardLabel: 'Hardware Badge',
        discussionPrompt:
            'If a friend asked what specs to look for in a budget laptop, what would you check?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-126',
    title: 'Financial Markets',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'Yale Univ. / Coursera',
    shortProvider: 'Coursera',
    duration: '~33 hours (4-6 weeks)',
    shortDuration: '33 hours',
    estimatedWeeks: 6,
    level: 'Beginner-Int.',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Iconic Robert Shiller finance course; rich weekly case debates',
    courseUrl: 'https://www.coursera.org/learn/learning-how-to-learn',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~COURSE!~learning-how-to-learn/XDP~COURSE!~learning-how-to-learn.jpeg',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand risk management, diversification, and behavioral finance',
        topicsCovered:
            'Probability, CAPM, diversification, behavioral finance biases',
        progressBoardLabel: 'Risk & Behavior',
        discussionPrompt:
            'Which behavioral finance bias have you noticed in your own spending or investing?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can explain how stocks, bonds, insurance, and central banks function',
        topicsCovered:
            'Corporate finance, debt vs. equity, insurance, Federal Reserve/central banks',
        progressBoardLabel: 'Stocks & Bonds',
        discussionPrompt:
            'Why is risk-pooling in insurance essential for modern economies?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I understand market efficiency, bubbles, and financial crises',
        topicsCovered:
            'Efficient markets, housing/financial crises, regulation, derivatives',
        progressBoardLabel: 'Bubbles & Crises',
        discussionPrompt:
            'What early warning sign of a financial bubble stands out most to you?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can evaluate investment banking, nonprofits, and democratized finance',
        topicsCovered:
            'Investment banking, fintech, microfinance, financial career ethics',
        progressBoardLabel: 'Finance & Society',
        discussionPrompt:
            'How can financial tools be designed to serve everyday people more fairly?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-127',
    title: 'Introduction to Bookkeeping and Accounting',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '8 hours (2 weeks)',
    shortDuration: '8 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + statement',
    bestFor: 'Double-entry accounting basics for founders & freelancers',
    courseUrl: 'https://www.open.edu/openlearn/work-skills',
    thumbnailUrl:
        'https://iad.microlink.io/lvMM3uI-PtCqN2KNtaE6tQV6BskaDDjXWRcFSGA9OohKyg8LMP4TyAr90UJP26dEMQlk5Vgen_k6bpkDNgnfkg.png',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can apply essential business numeracy and the accounting equation',
        topicsCovered:
            'Business numeracy, assets, liabilities, equity, accounting purpose',
        progressBoardLabel: 'Accounting Equation',
        discussionPrompt:
            'Why is keeping personal and business finances separate from Day 1 critical?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can record basic double-entry transactions and earn my Statement',
        topicsCovered:
            'Double-entry bookkeeping rules, debits/credits, record accuracy',
        progressBoardLabel: 'Bookkeeping Statement',
        discussionPrompt:
            'What finally made "debits and credits" click during this week\'s exercises?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-128',
    title: 'Fundamentals of Accounting',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '8 hours (2 weeks)',
    shortDuration: '8 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + statement',
    bestFor: 'Financial statements & business numeracy sprint',
    courseUrl: 'https://www.open.edu/openlearn/work-skills',
    thumbnailUrl:
        'https://iad.microlink.io/lvMM3uI-PtCqN2KNtaE6tQV6BskaDDjXWRcFSGA9OohKyg8LMP4TyAr90UJP26dEMQlk5Vgen_k6bpkDNgnfkg.png',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can distinguish profit from cash flow and read an income statement',
        topicsCovered:
            'Purpose of accounting, income statements, revenue vs. expenses',
        progressBoardLabel: 'Income Statements',
        discussionPrompt:
            'Why can a profitable business still run out of cash?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can interpret a basic balance sheet and earn my OpenLearn statement',
        topicsCovered:
            'Balance sheets, working capital, financial ratios, statement',
        progressBoardLabel: 'Balance Sheet Done',
        discussionPrompt:
            'Which financial ratio gives you the quickest snapshot of a business\'s health?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-129',
    title: 'Entrepreneurship - From Ideas to Reality',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'OpenLearn',
    shortProvider: 'OpenLearn',
    duration: '24 hours (4 weeks)',
    shortDuration: '24 hours',
    estimatedWeeks: 4,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Validating business ideas & launch planning with founder peers',
    courseUrl: 'https://www.open.edu/openlearn/work-skills',
    thumbnailUrl:
        'https://iad.microlink.io/lvMM3uI-PtCqN2KNtaE6tQV6BskaDDjXWRcFSGA9OohKyg8LMP4TyAr90UJP26dEMQlk5Vgen_k6bpkDNgnfkg.png',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can evaluate whether a business idea solves a painful customer problem',
        topicsCovered:
            'Idea generation, spotting opportunities, customer problem validation',
        progressBoardLabel: 'Idea Validation',
        discussionPrompt:
            'What small problem do you notice every week that people might pay to solve?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can map a realistic business model and choose a business structure',
        topicsCovered:
            'Value propositions, business models, legal structures, market fit',
        progressBoardLabel: 'Business Model',
        discussionPrompt:
            'What is the riskiest assumption in your idea, and how could you test it cheaply?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can outline early-stage startup finances, pricing, and launch ops',
        topicsCovered:
            'Startup costs, pricing basics, funding options, operational planning',
        progressBoardLabel: 'Finance & Launch',
        discussionPrompt:
            'How do you balance fair pricing for customers with sustainability?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Complete your venture roadmap and earn your OpenLearn digital badge',
        topicsCovered:
            'Growth planning, pitching your idea, digital badge assessment',
        progressBoardLabel: 'Startup Badge Earned',
        discussionPrompt:
            'What 48-hour experiment could you run to test your idea in the real world?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-130',
    title: 'Solution Monitoring and Adjusting (Business Analysis)',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'IBM SkillsBuild',
    shortProvider: 'IBM SkillsBuild',
    duration: '3-10 hours (2 weeks)',
    shortDuration: '3-10 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Evaluating business solutions & stakeholder change management',
    courseUrl: 'https://skillsbuild.org/learning-catalog',
    thumbnailUrl:
        'https://skillsbuild.org/api/social-image/2026/07/CourseCatalog_FB_LinkedIn.v3.jpg',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can evaluate whether a business solution actually delivered its target value',
        topicsCovered:
            'Solution evaluation, KPIs, spotting performance gaps, root-cause checks',
        progressBoardLabel: 'Solution Evaluation',
        discussionPrompt:
            'Why do teams rarely go back to measure whether a launched project actually worked?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Recommend enhancements, plan change management, and earn your IBM badge',
        topicsCovered:
            'Recommending improvements, change management strategy, stakeholder comms',
        progressBoardLabel: 'BA Change Badge',
        discussionPrompt:
            'How do you pitch a pivot or process change without making stakeholders defensive?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-131',
    title: 'Designing Compelling HubSpot Dashboards & Reporting',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'HubSpot Academy',
    shortProvider: 'HubSpot Academy',
    duration: '~1-6 hours (1-2 weeks)',
    shortDuration: '1-6 hours',
    estimatedWeeks: 2,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'RevOps/CRM reporting sprints for sales & ops teams',
    courseUrl: 'https://academy.hubspot.com/courses',
    thumbnailUrl:
        'https://api.microlink.io/?url=https%3A%2F%2Facademy.hubspot.com%2Fcourses&screenshot=true&meta=false&embed=screenshot.url',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can design clear HubSpot reports aligned to RevOps and marketing KPIs',
        topicsCovered:
            'HubSpot reporting basics, selecting chart types, filtering CRM data',
        progressBoardLabel: 'HubSpot Reports',
        discussionPrompt:
            'What CRM metric would give your team the clearest weekly pulse check?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Build a clean multi-report HubSpot dashboard and earn your certification',
        topicsCovered:
            'Dashboard layout, sharing permissions, certification exam',
        progressBoardLabel: 'HubSpot Dash Cert',
        discussionPrompt:
            'How do you keep a CRM dashboard focused so sales reps actually look at it?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-132',
    title: 'Lead Management with HubSpot',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'HubSpot Academy',
    shortProvider: 'HubSpot Academy',
    duration: '4 hours (1-2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Sales/marketing funnel workflows & CRM hygiene',
    courseUrl: 'https://academy.hubspot.com/courses',
    thumbnailUrl:
        'https://api.microlink.io/?url=https%3A%2F%2Facademy.hubspot.com%2Fcourses&screenshot=true&meta=false&embed=screenshot.url',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can organize lifecycle stages, lead scoring, and CRM contact hygiene',
        topicsCovered:
            'Contact management, lifecycle stages, lead qualification, segmentation',
        progressBoardLabel: 'Lead Lifecycle',
        discussionPrompt:
            'What makes a lead truly "sales-ready" versus needing more nurturing?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Configure automated lead routing workflows and earn your certification',
        topicsCovered:
            'Lead assignment, nurturing workflows, sales-marketing alignment, cert',
        progressBoardLabel: 'Lead Mgmt Cert',
        discussionPrompt:
            'Where do leads most often fall through the cracks between marketing and sales?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-133',
    title: 'Sales Hub Admin: Managing a Sales Team in HubSpot',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'HubSpot Academy',
    shortProvider: 'HubSpot Academy',
    duration: '4 hours (1-2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Sales operations setup & pipeline management',
    courseUrl: 'https://academy.hubspot.com/courses',
    thumbnailUrl:
        'https://api.microlink.io/?url=https%3A%2F%2Facademy.hubspot.com%2Fcourses&screenshot=true&meta=false&embed=screenshot.url',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can configure deal pipelines, user permissions, and team goals in HubSpot',
        topicsCovered:
            'Sales Hub setup, deal stages, permissions, territory/team management',
        progressBoardLabel: 'Sales Hub Setup',
        discussionPrompt:
            'Why is keeping deal stages strictly objective critical for accurate forecasting?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Set up sales forecasting dashboards and earn your HubSpot certification',
        topicsCovered:
            'Sales forecasting, quota tracking, automation, certification exam',
        progressBoardLabel: 'Sales Admin Cert',
        discussionPrompt:
            'What one CRM automation saves sales reps the most admin time?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-134',
    title: 'CS50 for Business Professionals',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'Harvard CS50',
    shortProvider: 'Harvard CS50',
    duration: '~6 weeks (6 weeks)',
    shortDuration: '6 weeks',
    estimatedWeeks: 6,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + CS50 cert',
    bestFor:
        'Computational thinking, cloud & tech strategy for non-tech managers',
    courseUrl: 'https://cs50.harvard.edu/x/courses/',
    thumbnailUrl: 'https://cs50.harvard.edu/x/2026/assets/sanders.jpg',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain computational thinking and how engineers break down problems',
        topicsCovered:
            'Computational thinking, binary, algorithms, abstraction for leaders',
        progressBoardLabel: 'Tech Thinking',
        discussionPrompt:
            'How does thinking in algorithms help non-tech managers write clearer specs?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I understand how programming languages and software stacks work',
        topicsCovered:
            'Programming languages, compiled vs. interpreted, codebases',
        progressBoardLabel: 'Languages & Stacks',
        discussionPrompt:
            'What question will you now feel more confident asking an engineering team?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can discuss internet technologies, APIs, and web architecture',
        topicsCovered: 'HTTP, DNS, IP, front-end vs. back-end, APIs',
        progressBoardLabel: 'Web & APIs',
        discussionPrompt:
            'How does understanding APIs spark new partnership or automation ideas?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can evaluate technology stacks and database choices for scalability',
        topicsCovered:
            'Tech stacks, relational vs. non-relational databases, data modeling',
        progressBoardLabel: 'Tech Stacks & DBs',
        discussionPrompt:
            'Why is choosing a "boring, proven" tech stack often smart for a startup?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'I can weigh cloud computing trade-offs, uptime, and cybersecurity risks',
        topicsCovered:
            'Cloud computing, scalability, security basics, risk management',
        progressBoardLabel: 'Cloud & Security',
        discussionPrompt:
            'How should a business leader balance moving fast with protecting customer data?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Complete the final business-tech synthesis and claim your CS50 cert',
        topicsCovered:
            'Emerging tech, managing tech teams, free CS50 certificate',
        progressBoardLabel: 'CS50B Cert Earned',
        discussionPrompt:
            'What was the biggest myth about software engineering that this course busted?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-135',
    title: 'Financial Analysis - Skills for Success (Partner Cert)',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'Univ. of Illinois / Grow with Google',
    shortProvider: 'Univ. of Illinois / Grow with Google',
    duration: '~1-2 months (4-6 weeks)',
    shortDuration: '1-2 months',
    estimatedWeeks: 6,
    level: 'Beginner-Int.',
    costTier: 'Paid w/ Financial Aid',
    costDetails: 'Paid w/ financial aid (courses auditable)',
    bestFor: 'Applied finance skills complementing data/business tracks',
    courseUrl: 'https://grow.google/certificates',
    thumbnailUrl: 'https://grow.google/root/static/images/og-image.png',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can read financial statements and calculate profitability & liquidity ratios',
        topicsCovered:
            'Income statement, balance sheet, cash flow, key financial ratios',
        progressBoardLabel: 'Financial Ratios',
        discussionPrompt:
            'Which financial statement tells you the most honest story about a company?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can build basic financial forecasts and time-value-of-money models',
        topicsCovered: 'Time value of money, NPV, IRR, forecasting cash flows',
        progressBoardLabel: 'NPV & Forecasting',
        discussionPrompt:
            'How does discounting future cash flows change how you judge an investment?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can evaluate capital budgeting decisions and business valuation basics',
        topicsCovered:
            'Capital budgeting, sensitivity analysis, valuation multiples',
        progressBoardLabel: 'Valuation Basics',
        discussionPrompt:
            'Why is running a best/base/worst-case sensitivity check so valuable?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Complete a company financial health case study and share your summary',
        topicsCovered:
            'Applied corporate finance case study, executive summary',
        progressBoardLabel: 'Finance Case Done',
        discussionPrompt:
            'What recommendation would you make to the company you analyzed?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-136',
    title: 'Sustainability Analyst Fundamentals (Partner Cert)',
    category: 'Project Management, IT Support & Business Fundamentals',
    provider: 'ASU / Grow with Google',
    shortProvider: 'ASU / Grow with Google',
    duration: '~1-2 months (4-6 weeks)',
    shortDuration: '1-2 months',
    estimatedWeeks: 6,
    level: 'Beginner-Int.',
    costTier: 'Paid w/ Financial Aid',
    costDetails: 'Paid w/ financial aid (courses auditable)',
    bestFor: 'ESG & sustainability project management fundamentals',
    courseUrl: 'https://grow.google/certificates',
    thumbnailUrl: 'https://grow.google/root/static/images/og-image.png',
    journeyCategory: JourneyCategory.entrepreneurship,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain core ESG frameworks and corporate sustainability drivers',
        topicsCovered:
            'ESG pillars, climate risk, sustainability reporting standards',
        progressBoardLabel: 'ESG Foundations',
        discussionPrompt:
            'Why are investors and customers demanding verifiable ESG data now?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can measure Scope 1, 2, and 3 emissions concepts and data sources',
        topicsCovered:
            'Carbon accounting basics, Scope 1/2/3 emissions, supply chain data',
        progressBoardLabel: 'Carbon Accounting',
        discussionPrompt:
            'Why is Scope 3 (supply chain) both the largest and hardest category to measure?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can evaluate circular economy and decarbonization project trade-offs',
        topicsCovered:
            'Circular economy, energy transition, cost-benefit analysis',
        progressBoardLabel: 'Decarbonization',
        discussionPrompt:
            'What operational change gives a company both cost savings and lower emissions?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Draft a sustainability action brief for a sample organization',
        topicsCovered:
            'ESG materiality assessment, stakeholder brief, capstone summary',
        progressBoardLabel: 'ESG Brief Done',
        discussionPrompt:
            'How do you turn sustainability goals from PR into measurable operations?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-137',
    title: 'Python Essentials 1',
    category: 'Other High-Value Courses',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '30 hours (4 weeks)',
    shortDuration: '30 hours',
    estimatedWeeks: 4,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Structured 4-week Python starter aligned to PCEP certification',
    courseUrl:
        'https://www.netacad.com/courses/python-essentials-1?courseLang=en-US',
    thumbnailUrl:
        'https://www.netacad.com/p/ff9e491c-49be-4734-803e-a79e6e83dab1/407c875e-1b8b-11ec-9621-0242ac130003/image.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can write basic Python scripts using variables, I/O, and operators',
        topicsCovered:
            'Modules 1-2: Python setup, literals, variables, operators, basic I/O',
        progressBoardLabel: 'Python Basics',
        discussionPrompt:
            'What felt easiest to pick up in Python during your very first week of coding?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can use loops, conditionals, and lists to process collections of data',
        topicsCovered:
            'Module 3: Boolean values, `if/elif/else`, `while/for` loops, lists',
        progressBoardLabel: 'Loops & Lists',
        discussionPrompt:
            'Which looping or list-slicing problem gave you the best feeling when it passed?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can organize code into clean Python functions, tuples, and dicts',
        topicsCovered:
            'Module 4: Functions, scopes, recursion, tuples, dicts, exceptions',
        progressBoardLabel: 'Functions & Dicts',
        discussionPrompt:
            'Why are dictionaries so useful for modeling real-world records like profiles?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Pass the Python Essentials 1 Final Exam and earn your Cisco badge',
        topicsCovered: 'Review of 4 modules, PE1 Final Exam (aligned to PCEP)',
        progressBoardLabel: 'PE1 Badge Earned',
        discussionPrompt:
            'Now that you have Python fundamentals down, what small script will you write?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-138',
    title: 'Python Essentials 2',
    category: 'Other High-Value Courses',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '~40 hours (5 weeks)',
    shortDuration: '40 hours',
    estimatedWeeks: 5,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'OOP, modules, exceptions & PCAP certification prep',
    courseUrl:
        'https://www.netacad.com/courses/python-essentials-2?courseLang=en-US',
    thumbnailUrl:
        'https://www.netacad.com/p/ff9e491c-49be-4734-803e-a79e6e83dab1/af69b996-f8df-4c80-a3d9-b7be32d16aad/image.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can organize multi-file Python projects using modules, packages, and PIP',
        topicsCovered:
            'Module 1: Modules, packages, `math/random/platform`, PIP',
        progressBoardLabel: 'Modules & PIP',
        discussionPrompt:
            'How does knowing how to install packages change what you can build in Python?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can manipulate strings cleanly and handle exceptions like a pro',
        topicsCovered:
            'Module 2: String methods, encoding, structured exception handling',
        progressBoardLabel: 'Strings & Exceptions',
        discussionPrompt:
            'Why is handling specific exceptions better than catching every error silently?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can design real-world models using Object-Oriented Programming (OOP)',
        topicsCovered:
            'Module 3 (Pt 1): Classes, objects, properties, methods, constructors',
        progressBoardLabel: 'OOP Core',
        discussionPrompt:
            'What real-world object helped classes and objects finally make sense to you?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can apply inheritance, generators, and file streams in Python',
        topicsCovered:
            'Module 3 (Pt 2) & Module 4: Inheritance, generators, file I/O, `os`',
        progressBoardLabel: 'Inheritance & Files',
        discussionPrompt:
            'When is working with real files (`os`, `datetime`) useful in everyday automation?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Pass the Python Essentials 2 Final Exam and earn your Cisco badge',
        topicsCovered: 'Full review and PE2 Final Exam (aligned to PCAP)',
        progressBoardLabel: 'PE2 Badge Earned',
        discussionPrompt:
            'Looking back at Week 1 of PE1 vs. today, what growth are you proudest of?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-139',
    title: 'Python (Kaggle Learn)',
    category: 'Other High-Value Courses',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~5 hours (1-2 weeks)',
    shortDuration: '5 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Fast syntax warm-up before Data Science/ML cohorts',
    courseUrl: 'https://www.kaggle.com/learn',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can write Python functions, booleans, lists, and loops cleanly',
        topicsCovered:
            'Syntax, variables, functions, booleans, conditionals, lists, loops',
        progressBoardLabel: 'Python Syntax',
        discussionPrompt:
            'What Python syntax feature (like list comprehensions) feels super clean?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the strings, dictionaries & libraries exercises and earn your cert',
        topicsCovered:
            'Strings, dictionaries, working with external libraries, final exercises',
        progressBoardLabel: 'Python Cert Earned',
        discussionPrompt:
            'Which Kaggle Data Science course are you jumping into next with Python?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-140',
    title: 'Scientific Computing with Python',
    category: 'Other High-Value Courses',
    provider: 'freeCodeCamp',
    shortProvider: 'freeCodeCamp',
    duration: '~300 hours (6-8 weeks)',
    shortDuration: '300 hours',
    estimatedWeeks: 8,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Algorithms, OOP & 5 practical Python projects',
    courseUrl:
        'https://www.freecodecamp.org/learn/scientific-computing-with-python',
    thumbnailUrl:
        'https://cdn.freecodecamp.org/platform/universal/fcc_meta_1920X1080-indigo.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can work with Python strings, lists, dictionaries, and file parsing',
        topicsCovered:
            'Python fundamentals, data structures, string/file manipulation',
        progressBoardLabel: 'Py Data Core',
        discussionPrompt:
            'Which Python data structure do you reach for most often and why?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone: 'Finish the Arithmetic Formatter & Time Calculator projects',
        topicsCovered:
            'Algorithms, string formatting, edge-case handling, 2 projects',
        progressBoardLabel: 'Projects 1-2 Done',
        discussionPrompt:
            'How did writing test cases for edge cases (like midnight wrap) help?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish the Budget App project using Object-Oriented Programming',
        topicsCovered:
            'OOP classes, methods, string representations, Budget App project',
        progressBoardLabel: 'Project 3: Budget',
        discussionPrompt:
            'How did organizing the Budget App into a `Category` class simplify your code?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone: 'Finish the Polygon Area Calculator OOP inheritance project',
        topicsCovered:
            'OOP inheritance, polymorphism, geometry methods, Project 4',
        progressBoardLabel: 'Project 4: Polygon',
        discussionPrompt:
            'When does inheritance make sense versus keeping classes separate?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone: 'Finish the Probability Calculator simulation project',
        topicsCovered:
            'Random sampling, Monte Carlo simulation, statistical experiments',
        progressBoardLabel: 'Project 5: Sim',
        discussionPrompt:
            'How cool was it to estimate real probabilities by running thousands of trials?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Review algorithms/OOP and claim your Scientific Computing cert',
        topicsCovered:
            'Full Python/OOP review and freeCodeCamp certification claim',
        progressBoardLabel: 'SciPy Cert Earned',
        discussionPrompt:
            'Which of the 5 projects challenged your problem-solving skills the most?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-141',
    title: 'CS50\'s Introduction to Programming with Python (CS50P)',
    category: 'Other High-Value Courses',
    provider: 'Harvard CS50',
    shortProvider: 'Harvard CS50',
    duration: '~9 weeks (8 weeks)',
    shortDuration: '9 weeks',
    estimatedWeeks: 9,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + CS50 cert',
    bestFor: 'Gold-standard beginner Python problem sets & final project',
    courseUrl: 'https://cs50.harvard.edu/x/courses/',
    thumbnailUrl: 'https://cs50.harvard.edu/x/2026/assets/sanders.jpg',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: true,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'Finish Problem Sets 0-1 (Functions, Variables & Conditionals)',
        topicsCovered:
            'Functions, variables, conditionals, `match`, input handling',
        progressBoardLabel: 'PSet 0-1 Done',
        discussionPrompt:
            'How did `check50` automated tests challenge you to think about edge cases?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish Problem Set 2 (Loops) and share a clever loop solution',
        topicsCovered: '`while`, `for`, lists, dictionaries, iterating cleanly',
        progressBoardLabel: 'PSet 2: Loops',
        discussionPrompt:
            'What was the most interesting bug you ran into during Loops?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish Problem Set 3 (Exceptions) with rock-solid input validation',
        topicsCovered: '`try/except`, `raise`, `else`, defensive programming',
        progressBoardLabel: 'PSet 3: Exceptions',
        discussionPrompt:
            'How does defensive coding change your mindset from "happy path" to "real users"?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'Finish Problem Set 4 (Libraries) using external APIs and packages',
        topicsCovered: 'Standard library (`random`, `sys`), `pip`, JSON APIs',
        progressBoardLabel: 'PSet 4: APIs & Libs',
        discussionPrompt:
            'Which API or library problem felt most like building a real-world app?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Finish Problem Set 5 (Unit Tests) and verify code with `pytest`',
        topicsCovered: 'Writing unit tests with `pytest`, testing edge cases',
        progressBoardLabel: 'PSet 5: Unit Tests',
        discussionPrompt:
            'Why do experienced developers write tests even when code seems to work?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Finish Problem Set 6 (File I/O) reading/writing CSVs and images',
        topicsCovered:
            'Reading/writing `.txt` and `.csv` files, `Pillow` image processing',
        progressBoardLabel: 'PSet 6: File I/O',
        discussionPrompt:
            'What repetitive CSV-cleaning or file task could you automate now?',
      ),
      CourseWeekBreakdown(
        weekNumber: 7,
        weekLabel: 'Week 7',
        milestone:
            'Finish Problem Sets 7-8 (Regex & Object-Oriented Programming)',
        topicsCovered:
            'Regular expressions (`re`), classes, properties, operator overloading',
        progressBoardLabel: 'PSet 7-8: Regex/OOP',
        discussionPrompt: 'Which felt more mind-bending—regex or OOP—and why?',
      ),
      CourseWeekBreakdown(
        weekNumber: 8,
        weekLabel: 'Week 8',
        milestone:
            'Submit your CS50P Final Project and claim your free CS50 certificate',
        topicsCovered:
            'Designing, testing, documenting a custom Python final project',
        progressBoardLabel: 'Final Project & Cert',
        discussionPrompt:
            'What inspired your final project, and what would you add next?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-142',
    title: 'CS50\'s Introduction to Databases with SQL (CS50 SQL)',
    category: 'Other High-Value Courses',
    provider: 'Harvard CS50',
    shortProvider: 'Harvard CS50',
    duration: '~7 weeks (6 weeks)',
    shortDuration: '7 weeks',
    estimatedWeeks: 7,
    level: 'Beginner-Int.',
    costTier: 'Fully Free',
    costDetails: 'Free + CS50 cert',
    bestFor: 'Deep relational database design, querying & optimization',
    courseUrl: 'https://cs50.harvard.edu/x/courses/',
    thumbnailUrl: 'https://cs50.harvard.edu/x/2026/assets/sanders.jpg',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone: 'Finish Problem Sets 0-1 (Querying & Relating tables)',
        topicsCovered:
            '`SELECT`, `WHERE`, `GROUP BY`, `JOIN`, subqueries, sets',
        progressBoardLabel: 'SQL Querying & Joins',
        discussionPrompt:
            'How did multi-table `JOIN`s sharpen how you visualize table relationships?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone: 'Finish Problem Set 2 (Designing schemas from scratch)',
        topicsCovered:
            '`CREATE TABLE`, data types, primary/foreign keys, normalization',
        progressBoardLabel: 'Schema Design',
        discussionPrompt:
            'Why does spending extra time on a clean schema save massive headaches later?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'Finish Problem Set 3 (Writing, updating & deleting data safely)',
        topicsCovered: '`INSERT`, `UPDATE`, `DELETE`, triggers, soft deletions',
        progressBoardLabel: 'Writing Data',
        discussionPrompt:
            'What is the value of "soft deletes" instead of permanently deleting rows?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone: 'Finish Problem Set 4 (Viewing data with Views & CTEs)',
        topicsCovered:
            'SQL Views, temporary views, CTEs, securing data exposure',
        progressBoardLabel: 'Views & CTEs',
        discussionPrompt:
            'How can SQL Views help practical queries while protecting sensitive columns?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Finish Problem Set 5 (Optimizing queries with Indexes & Transactions)',
        topicsCovered:
            'B-tree indexes, query plans, concurrency, ACID transactions',
        progressBoardLabel: 'Optimization',
        discussionPrompt:
            'What surprised you about how much faster an index makes a slow query?',
      ),
      CourseWeekBreakdown(
        weekNumber: 6,
        weekLabel: 'Week 6',
        milestone:
            'Submit your CS50 SQL Final Project and claim your free CS50 certificate',
        topicsCovered:
            'Scaling databases, custom database final project, CS50 certificate',
        progressBoardLabel: 'SQL Project & Cert',
        discussionPrompt:
            'What real-world app or dataset did you model in your final project?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-143',
    title: 'CS50\'s Introduction to Programming with R (CS50 R)',
    category: 'Other High-Value Courses',
    provider: 'Harvard CS50',
    shortProvider: 'Harvard CS50',
    duration: '~7 weeks (5-7 weeks)',
    shortDuration: '7 weeks',
    estimatedWeeks: 7,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + CS50 cert',
    bestFor: 'Statistical programming & data manipulation in R',
    courseUrl: 'https://cs50.harvard.edu/x/courses/',
    thumbnailUrl: 'https://cs50.harvard.edu/x/2026/assets/sanders.jpg',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'Finish Problem Sets 1-2 (Representing & Transforming Data in R)',
        topicsCovered: 'RStudio, vectors, data frames, subsetting, filtering',
        progressBoardLabel: 'R Data Basics',
        discussionPrompt:
            'How does working with vectors in R feel compared to Excel or Python?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone: 'Finish Problem Set 3 (Applying Functions & Loops in R)',
        topicsCovered: 'Writing custom R functions, `apply` family, loops',
        progressBoardLabel: 'R Functions',
        discussionPrompt:
            'Which repetitive data check became cleaner once wrapped in an R function?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone: 'Finish Problem Set 4 (Tidying Data with Tidyverse)',
        topicsCovered:
            'Tidyverse, `dplyr`, `tidyr`, piping (`|>`), reshaping data',
        progressBoardLabel: 'Tidyverse',
        discussionPrompt:
            'Why does the Tidyverse pipe operator make data workflows so readable?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone: 'Finish Problem Set 5 (Visualizing Data with `ggplot2`)',
        topicsCovered:
            'Grammar of graphics, `ggplot2` aesthetics, geoms, facets',
        progressBoardLabel: 'ggplot2 Visuals',
        discussionPrompt:
            'What `ggplot2` chart customization made your plot publication-ready?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Finish Problem Set 6 (Testing & Packaging R programs) + Final Project',
        topicsCovered:
            'Unit testing (`testthat`), R packages, Final Project & CS50 cert',
        progressBoardLabel: 'CS50R Cert Earned',
        discussionPrompt:
            'What dataset or research question did you explore in your CS50R project?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-144',
    title: 'Python for Everybody (Specialization / Course 1)',
    category: 'Other High-Value Courses',
    provider: 'Univ. of Michigan / Coursera',
    shortProvider: 'Coursera',
    duration: '~19 hours (3-4 weeks)',
    shortDuration: '19 hours',
    estimatedWeeks: 4,
    level: 'Beginner',
    costTier: 'Free Audit',
    costDetails: 'Free audit (paid cert / aid)',
    bestFor: 'Gentle, widely loved Python intro for non-CS learners',
    courseUrl:
        'https://www.coursera.org/professional-certificates/google-it-support',
    thumbnailUrl:
        'https://s3.amazonaws.com/coursera_assets/meta_images/generated/XDP/XDP~SPECIALIZATION!~google-it-support/XDP~SPECIALIZATION!~google-it-support.jpeg',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: true,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can install Python and write my first variables and expressions',
        topicsCovered: 'Why we program, variables, expressions, statements',
        progressBoardLabel: 'Py4E Basics',
        discussionPrompt:
            'What everyday problem first made you curious to learn programming?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can use conditional logic (`if/else`) and `try/except` in Python',
        topicsCovered: 'Conditional execution, `try/except` error handling',
        progressBoardLabel: 'Conditionals',
        discussionPrompt:
            'How does `try/except` keep a program from crashing on bad user input?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can build reusable Python functions and `while`/`for` loops',
        topicsCovered:
            'Defining functions, parameters, definite/indefinite loops',
        progressBoardLabel: 'Functions & Loops',
        discussionPrompt:
            'What clicked about `return` values versus `print` statements?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-145',
    title: 'Google IT Automation with Python Professional Certificate',
    category: 'Other High-Value Courses',
    provider: 'Google / Coursera',
    shortProvider: 'Coursera',
    duration: '~6 months (8 weeks/track)',
    shortDuration: '6 months',
    estimatedWeeks: 8,
    level: 'Intermediate',
    costTier: 'Paid w/ Financial Aid',
    costDetails: 'Paid w/ financial aid (courses auditable)',
    bestFor: 'Git, Python automation & cloud troubleshooting for IT pros',
    courseUrl: 'https://grow.google/certificates',
    thumbnailUrl: 'https://grow.google/root/static/images/og-image.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.coursera,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can automate everyday OS and file tasks using Python scripts',
        topicsCovered:
            'Course 1: Crash Course on Python, loops, strings, lists, dicts',
        progressBoardLabel: 'Python Crash Course',
        discussionPrompt:
            'What boring file or folder task on your computer could Python automate?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can use Python to read/write files, CSVs, and regex log patterns',
        topicsCovered:
            'Course 2: Using Python to Interact with OS, files, CSV, regex',
        progressBoardLabel: 'OS & Regex',
        discussionPrompt:
            'How can regex save hours when hunting through server log files?',
      ),
      CourseWeekBreakdown(
        weekNumber: 3,
        weekLabel: 'Week 3',
        milestone:
            'I can manage code versions, branches, and PRs using Git and GitHub',
        topicsCovered:
            'Course 3: Introduction to Git and GitHub, branching, merge conflicts',
        progressBoardLabel: 'Git & GitHub',
        discussionPrompt:
            'Why is resolving your first merge conflict a rite of passage for devs?',
      ),
      CourseWeekBreakdown(
        weekNumber: 4,
        weekLabel: 'Week 4',
        milestone:
            'I can debug slow systems and use Configuration Management (Puppet)',
        topicsCovered:
            'Courses 4-5: Troubleshooting & debugging, cloud config management',
        progressBoardLabel: 'Debug & Config',
        discussionPrompt:
            'What systematic steps help you isolate whether a bug is code or config?',
      ),
      CourseWeekBreakdown(
        weekNumber: 5,
        weekLabel: 'Week 5',
        milestone:
            'Build an automated Python log-report & web-service capstone project',
        topicsCovered:
            'Course 6: Automating Real-World Tasks with Python, APIs, capstone',
        progressBoardLabel: 'Automation Capstone',
        discussionPrompt:
            'Which automation script from this track feels most useful in real IT ops?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-146',
    title:
        'Microsoft Azure Fundamentals: Describe Cloud Concepts (AZ-900 Pt 1)',
    category: 'Other High-Value Courses',
    provider: 'Microsoft Learn',
    shortProvider: 'Microsoft Learn',
    duration: '~2-3 hours (2 weeks)',
    shortDuration: '2-3 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Shared responsibility, cloud models & Azure basics',
    courseUrl:
        'https://learn.microsoft.com/en-us/training/paths/microsoft-azure-fundamentals-describe-cloud-concepts/',
    thumbnailUrl:
        'https://learn.microsoft.com/training/achievements/microsoft-azure-fundamentals-describe-cloud-concepts-social.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain cloud computing, CapEx vs. OpEx, and shared responsibility',
        topicsCovered:
            'Cloud benefits, consumption-based model, shared responsibility',
        progressBoardLabel: 'Cloud Concepts',
        discussionPrompt:
            'How would you explain the shared responsibility model using a simple analogy?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'I can compare IaaS, PaaS, SaaS, and cloud deployment models + badge',
        topicsCovered:
            'Public/private/hybrid cloud, IaaS vs. PaaS vs. SaaS, assessment',
        progressBoardLabel: 'Cloud Basics Badge',
        discussionPrompt:
            'Think of a tool you use daily—is it SaaS, PaaS, or IaaS, and why?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-147',
    title: 'Introduction to IoT and Digital Transformation',
    category: 'Other High-Value Courses',
    provider: 'Cisco Networking Academy',
    shortProvider: 'Cisco NetAcad',
    duration: '6 hours (1-2 weeks)',
    shortDuration: '6 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + badge',
    bestFor: 'Connected devices, sensors & automation discussions',
    courseUrl: 'https://www.netacad.com/',
    thumbnailUrl:
        'https://netacad.com/sfa-assets/images/png/landingBannerImage.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can explain how IoT sensors, networks, and data drive automation',
        topicsCovered:
            'IoT ecosystem, sensors/actuators, connecting things, edge vs. cloud',
        progressBoardLabel: 'IoT Ecosystem',
        discussionPrompt:
            'What everyday object in your city or home would benefit most from smart sensors?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Pass the IoT final assessment and earn your Cisco digital badge',
        topicsCovered:
            'AI + IoT integration, security risks in IoT, digital transformation, badge',
        progressBoardLabel: 'IoT Badge Earned',
        discussionPrompt:
            'What privacy or security risk worries you most as more devices go online?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-148',
    title: 'Google Cloud Skills Boost Catalog (Cloud Digital Leader / Labs)',
    category: 'Other High-Value Courses',
    provider: 'Google Cloud Skills Boost',
    shortProvider: 'Google Cloud',
    duration: '~8-15 hours (2-4 weeks)',
    shortDuration: '8-15 hours',
    estimatedWeeks: 4,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free path (labs/certs vary)',
    bestFor: 'Cloud literacy & hands-on GCP sandbox labs',
    courseUrl: 'https://www.cloudskillsboost.google/',
    thumbnailUrl: 'https://www.skills.google/super_G_optimized.png',
    journeyCategory: JourneyCategory.softwareEngineering,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I understand cloud digital transformation and Google Cloud core products',
        topicsCovered:
            'Cloud Digital Leader: Digital transformation, data/AI, modernization',
        progressBoardLabel: 'Cloud Leader Core',
        discussionPrompt:
            'Why do companies migrate to the cloud for speed and AI—not just cost?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Complete a hands-on GCP sandbox lab and earn your Google Skills badge',
        topicsCovered:
            'GCP console, Compute/Cloud Run/BigQuery lab, cloud security, badge',
        progressBoardLabel: 'GCP Lab Badge',
        discussionPrompt:
            'What was the coolest thing about spinning up real cloud resources in a lab?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-149',
    title: 'Planning a Website for a Small Business with IBM Bob',
    category: 'Other High-Value Courses',
    provider: 'IBM SkillsBuild',
    shortProvider: 'IBM SkillsBuild',
    duration: '<1 hour (1 week)',
    shortDuration: '1 hour',
    estimatedWeeks: 1,
    level: 'Intermediate',
    costTier: 'Fully Free',
    costDetails: 'Free (activity)',
    bestFor: 'AI-assisted SDLC planning & prototyping workshop',
    courseUrl: 'https://skillsbuild.org/',
    thumbnailUrl:
        'https://skillsbuild.org/api/social-image/2026/07/Home_Linkedin_and_Facebook.jpg',
    journeyCategory: JourneyCategory.other,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'Use AI Plan & Agent modes to scope and generate a small-business website',
        topicsCovered:
            'IBM Bob Ask/Plan/Agent modes, SDLC planning, prompt engineering',
        progressBoardLabel: 'AI SDLC Sprint',
        discussionPrompt:
            'How did reviewing an AI-generated plan *before* generating code improve the site?',
      ),
    ],
  ),
  FinishXCourse(
    id: 'FX-150',
    title: 'Intro to AI Ethics (Kaggle Learn)',
    category: 'Other High-Value Courses',
    provider: 'Kaggle Learn',
    shortProvider: 'Kaggle Learn',
    duration: '~4 hours (1-2 weeks)',
    shortDuration: '4 hours',
    estimatedWeeks: 2,
    level: 'Beginner',
    costTier: 'Fully Free',
    costDetails: 'Free + cert',
    bestFor: 'Practical moral-design frameworks for tech & data cohorts',
    courseUrl: 'https://www.kaggle.com/learn',
    thumbnailUrl:
        'https://www.kaggle.com/static/images/kaggle-wordmark-gradient.png',
    journeyCategory: JourneyCategory.dataScience,
    resourceType: ResourceType.other,
    isFeatured: false,
    isPopular: false,
    weeklyBreakdowns: [
      CourseWeekBreakdown(
        weekNumber: 1,
        weekLabel: 'Week 1',
        milestone:
            'I can identify algorithmic bias and apply human-centered AI design',
        topicsCovered:
            'Human-centered design for AI, identifying bias in data/models',
        progressBoardLabel: 'AI Bias Check',
        discussionPrompt:
            'Where have you seen an algorithm make an unfair assumption in real life?',
      ),
      CourseWeekBreakdown(
        weekNumber: 2,
        weekLabel: 'Week 2',
        milestone:
            'Finish the Model Cards & explainability exercises and earn your Kaggle cert',
        topicsCovered:
            'AI fairness metrics, Model Cards documentation, final exercises',
        progressBoardLabel: 'AI Ethics Cert',
        discussionPrompt:
            'Why should every production ML model ship with a transparent "Model Card"?',
      ),
    ],
  ),
];
