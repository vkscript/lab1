
import Foundation

enum Genre: String, CaseIterable, Codable {
    case fiction, nonFiction, mystery, sciFi, biography, fantasy
}

enum BookErorr : Error, LocalizedError {
    case emptyId, emptyTitle, emptyAuthor, wrongYear
    
    var errorDescription: String {
        switch self {
        case .emptyId: return "Уникальный номекр книги не может быть пустым"
        case .emptyTitle: return "Название не может быть пустым"
        case .emptyAuthor: return "Автор не может быть пустым"
        case .wrongYear: return "Год публикации должен быть в разумном диапазоне (1400…текущий год)"
        }
    }
}

struct Book: Identifiable, Codable, Equatable {
    static let minPubYear = 1400
    static let maxPubYear = 2026
    
    init(id: String, title: String, author: String, publicationYear: Int? = nil, genre: Genre) throws {
        guard id != "" else {
            throw BookErorr.emptyId
        }
        guard title != "" else {
            throw BookErorr.emptyTitle
        }
        guard author != "" else {
            throw BookErorr.emptyAuthor
        }
        guard (Book.minPubYear <= publicationYear ?? 2000) && (publicationYear ?? 2000 <= Book.maxPubYear) else {
            throw BookErorr.wrongYear
        }
        self.id = id
        self.title = title
        self.author = author
        self.publicationYear = publicationYear
        self.genre = genre
        self.tags = []
    }
    
    func toPrint() -> String {
        return "#\(self.id) \"\(self.title)\" \(self.author) (\(self.publicationYear ?? 0000))"
    }

    let id: String
    var title: String
    var author: String
    var publicationYear: Int?
    var genre: Genre
    var tags: [String] = []
}

enum BookShelfErorr : Error, LocalizedError {
    case bookIdAlreadyExists, bookIdDoesNotExists, emptyId
    
    var errorDescription: String {
        switch self {
        case .bookIdAlreadyExists: return "Нельзя добавить две книги с одинаковым id"
        case .bookIdDoesNotExists: return "Книга с данным id не найдена"
        case .emptyId: return "Уникальный номекр книги не может быть пустым"
        }
    }
}

enum SearchQuery {
    case title(String)
    case author(String)
}

protocol BookShelfProtocol {
    func add(_ book: Book) throws
    func delete(id: String) throws
    func list() -> [Book]
    func search(_ query: SearchQuery) -> [Book]
}

class BookShelf : BookShelfProtocol {
    var books = Dictionary<String, Book>()
    
    func add(_ book: Book) throws {
        guard books[book.id] == nil else {
            throw BookShelfErorr.bookIdAlreadyExists
        }
        books[book.id] = book
    }
    
    func delete(id: String) throws {
        guard books.removeValue(forKey: id) != nil else {
            throw BookShelfErorr.bookIdDoesNotExists
        }
    }
    
    func list() -> [Book] {
        return Array(books.values)
    }
    
    func search(_ query: SearchQuery) -> [Book] {
        switch query {
        case SearchQuery.title(let str):
            return Array(books.filter { (key: String, value: Book) in value.title == str }.values)
        case SearchQuery.author(let str):
            return Array(books.filter { (key: String, value: Book) in value.author == str }.values)
        }
    }
}

// =================================================

print("Привет в мою программу, которую я написал на коленке за два часа без нейросетей. Выберите цифру для действия")

let bookShelf: BookShelfProtocol = BookShelf()

while true {
    print("""
        0. Выход
        1. Добавить книгу
        2. Удалить книгу
        3. Вывести список книг
        4. Поиск книги
        """)
    switch readLine() {
    case "0":
        print("Пока-пока!")
        exit(0)
    case "1":
        print("Введите уникальный номер книги: ", terminator: "")
        let bookid = readLine() ?? ""
        print("Введите название книги: ", terminator: "")
        let title = readLine() ?? ""
        print("Введите автора книги: ", terminator: "")
        let author = readLine() ?? ""
        print("Введите год книги: ", terminator: "")
        let year = Int(readLine() ?? "")
        print("Выберите жанр (", terminator: "")
        for genre in Genre.allCases {
            print(genre, terminator: ", ")
        }
        print("): ", terminator: "")
        var genre: Genre? = Genre(rawValue: readLine() ?? "")
        while genre == nil {
            print("Нет такого жанра. Выберите жанр: ", terminator: "")
            genre = Genre(rawValue: readLine() ?? "")
        }

        do {
            let book = try Book(id: bookid, title: title, author: author, publicationYear: year, genre: genre!)  // todo: how to do it without '!'?
            try bookShelf.add(book)
            print("Книга успешно добавлена!")
        } catch let err as BookErorr {
            print("Ошибка:", err.errorDescription)
        } catch let err as BookShelfErorr {
            print("Ошибка:", err.errorDescription)
        }

    case "2":
        print("Введите уникальный номер книги: ", terminator: "")
        let bookid = readLine() ?? ""
        do {
            try bookShelf.delete(id: bookid)
            print("Книга успешно удалена!")
        } catch let err as BookShelfErorr {
            print("Ошибка:", err.errorDescription)
        }
    case "3":
        for book in bookShelf.list() {
            print(book.toPrint())
        }
    case "4":
        print("Как мы будем искать книгу? По автору (1) или по названию (2)?")
        
        let result: [Book]
        switch readLine() {
        case "1":
            print("Введите автора книги: ", terminator: "")
            let author = readLine() ?? ""
            result = bookShelf.search(SearchQuery.author(author))
        case "2":
            print("Введите название книги: ", terminator: "")
            let title = readLine() ?? ""
            result = bookShelf.search(SearchQuery.title(title))
        default:
            print("Я не понял команду. Просто напишите цифру")
            continue
        }
        
        for book in result {
            print(book.toPrint())
        }
    default:
        print("Я не понял команду. Попробуйте ещё раз")
    }
    
}

print("Смотри, пасхалка! =^.^= \nПо идеи ты не должен дойти до этого места...")
