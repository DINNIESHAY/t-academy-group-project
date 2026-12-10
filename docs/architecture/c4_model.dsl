workspace "StudyHelper" {
    model {
        student = person "Учащийся" "Готовится к экзаменам"

        studyHelper = softwareSystem "StudyHelper" "Веб-приложение для планирования подготовки и работы с учебными материалами" {
            frontend = container "Frontend" "Интерфейс для клиентов" "React 18+"
            backend = container "Backend" "Валидирует, обрабатывает бизнес-логику, управляет данными" "Java 17+, Spring Boot 3.x.x" {
                auth = component "Модуль аутентификации и контроля доступа" "Регистрирует пользователей, выдаёт JWT при входе, проверяет доступ к защищённым маршрутам и обрабатывает сброс пароля" "Spring MVC, Spring Security, Spring Data JPA"
                exams = component "Модуль экзаменов" "Управляет экзаменами учащегося, их названиями и датами" "Spring MVC, Spring Validation, Spring Data JPA"
                topics = component "Модуль тем" "Управляет темами экзаменов и сохраняет темы, полученные при импорте билетов" "Spring MVC, Spring Validation, Spring Data JPA"
                ticketImport = component "Модуль импорта билетов" "Извлекает текст из загруженных файлов, запрашивает у AI список тем и передаёт его на сохранение" "Spring MVC"
                selfAssessment = component "Модуль самооценки знаний" "Проверяет и сохраняет самооценки учащегося по темам" "Spring MVC, Spring Validation, Spring Data JPA"
                availability = component "Модуль учёта доступного времени" "Проверяет и сохраняет дни и часы, выделенные на подготовку" "Spring MVC, Spring Validation, Spring Data JPA"
                planning = component "Модуль планирования подготовки" "Запрашивает у AI создание или пересчёт расписания, и сохраняет план" "Spring MVC, Spring Data JPA"
                progress = component "Модуль учёта прогресса" "Фиксирует выполнение занятий, закрывает учебный день и запрашивает пересчёт плана при пропусках" "Spring MVC, Spring Data JPA"
                notes = component "Модуль конспектов" "Создаёт, обновляет и выдаёт конспекты по темам" "Spring MVC, Spring Validation, Spring Data JPA"
                testing = component "Модуль тестирования" "Запрашивает у AI вопросы по конспекту, проверяет ответы и сохраняет результаты" "Spring MVC, Spring Data JPA"
                aiIntegration = component "Модуль интеграции с AI" "Передаёт запросы внешнему AI-агенту и возвращает результаты компонентам Backend"
            }
            database = container "База данных" "Хранит данные" "PostgreSQL 14+" {
                tags "Database"
            }
        }

        aiAgent = softwareSystem "AI-агент" "Внешний сервис, выполняющий AI-запросы" {
            tags "External"
        }

        emailService = softwareSystem "Почтовый сервис" "Внешний сервис доставки писем" {
            tags "External"
        }

        student -> studyHelper "Использует"
        studyHelper -> aiAgent "Отправляет запросы для AI-функций и получает результаты"
        studyHelper -> emailService "Запрашивает отправку письма для восстановления пароля"
        emailService -> student "Отправляет письмо со ссылкой для сброса пароля"

        student -> frontend "Использует"
        frontend -> backend "Вызывает API, передаёт JWT в защищённых запросах" "HTTPS"
        backend -> database "Читает и сохраняет данные"
        backend -> aiAgent "Отправляет запросы для AI-функций и получает результаты"
        backend -> emailService "Запрашивает отправку письма для восстановления пароля"

        frontend -> auth "Отправляет данные регистрации и входа, получает JWT, запрашивает восстановление пароля" "HTTPS"
        frontend -> exams "Запрашивает список экзаменов, отправляет названия и даты экзаменов" "HTTPS + JWT"
        frontend -> topics "Запрашивает темы выбранного экзамена, отправляет данные форм тем" "HTTPS + JWT"
        frontend -> ticketImport "Загружает файл с билетами для выбранного экзамена" "HTTPS + JWT"
        frontend -> selfAssessment "Запрашивает и отправляет самооценки по темам" "HTTPS + JWT"
        frontend -> availability "Запрашивает и отправляет доступные дни и часы" "HTTPS + JWT"
        frontend -> planning "Запрашивает создание и просмотр плана подготовки" "HTTPS + JWT"
        frontend -> progress "Отправляет отметки о выполнении занятий и запрос на завершение дня" "HTTPS + JWT"
        frontend -> notes "Запрашивает конспекты и отправляет их текст" "HTTPS + JWT"
        frontend -> testing "Запрашивает вопросы теста и отправляет ответы" "HTTPS + JWT"

        auth -> database "Читает и сохраняет учётные записи и данные токенов сброса пароля" "JDBC"
        auth -> emailService "Передаёт email получателя и ссылку для сброса пароля"
        exams -> database "Читает и сохраняет экзамены" "JDBC"
        topics -> database "Читает и сохраняет темы экзаменов" "JDBC"
        selfAssessment -> database "Читает и сохраняет самооценки" "JDBC"
        availability -> database "Читает и сохраняет часы для занятий" "JDBC"
        planning -> database "Читает и сохраняет планы подготовки" "JDBC"
        progress -> database "Читает и сохраняет отметки и итоги учебного дня" "JDBC"
        notes -> database "Читает и сохраняет конспекты" "JDBC"
        testing -> database "Сохраняет результаты тестов" "JDBC"

        topics -> exams "Проверяет, что экзамен принадлежит учащемуся"
        ticketImport -> aiIntegration "Передаёт текст билетов и запрашивает список тем"
        ticketImport -> topics "Передаёт темы для сохранения в экзамене"
        selfAssessment -> topics "Проверяет доступ к теме перед сохранением оценки"
        planning -> exams "Получает даты экзаменов"
        planning -> topics "Получает список тем для экзаменов"
        planning -> selfAssessment "Получает самооценки по темам"
        planning -> availability "Получает доступные часы для занятий"
        progress -> planning "Запрашивает занятия из плана и передаёт невыполненные занятия для пересчёта"
        notes -> topics "Проверяет доступ к теме конспекта"
        testing -> topics "Получает данные выбранной темы"
        planning -> aiIntegration "Запрашивает новый план или пересчёт после пропусков"
        testing -> aiIntegration "Запрашивает вопросы для теста по теме"
        aiIntegration -> aiAgent "Запрашивает планирование, генерацию вопросов и извлечение тем из текста билетов"
    }

    views {
        systemContext studyHelper "SystemContext" {
            title "StudyHelper"
            include *
            autoLayout lr
            properties {
                "structurizr.metadata" "false"
            }
        }

        container studyHelper "Containers" {
            title "StudyHelper"
            include *
            autoLayout lr
            properties {
                "structurizr.metadata" "false"
            }
        }

        component backend "BackendComponents" {
            title "StudyHelper"
            include frontend auth exams topics ticketImport selfAssessment availability planning progress notes testing aiIntegration database aiAgent emailService
            autoLayout lr
            properties {
                "structurizr.metadata" "false"
            }
        }

        styles {
            element "Person" {
                shape Person
                background #173f65
                color #ffffff
            }
            element "Software System" {
                background #24658d
                color #ffffff
            }
            element "Container" {
                background #24658d
                color #ffffff
            }
            element "Component" {
                background #e1eef7
                color #173f65
            }
            element "Database" {
                shape Cylinder
            }
            element "External" {
                background #525c66
                color #ffffff
            }
        }
    }
}
