//
//  QuizQuestions.swift
//  GJLS Mama Sabi
//

struct QuizQuestion {
    let question: String
    let answer: String
    let wrong: [String]
}

enum QuizBank {
    static let all: [QuizQuestion] = [
        QuizQuestion(question: "Bakso paling enak disajikan dengan apa?", answer: "Sambal dan kecap", wrong: ["Saus tiram", "Madu dan keju"]),
        QuizQuestion(question: "Tahu Sumedang berasal dari kota mana?", answer: "Sumedang", wrong: ["Malang", "Solo"]),
        QuizQuestion(question: "Cilok terbuat dari bahan utama apa?", answer: "Tepung tapioka", wrong: ["Beras merah", "Kacang hijau"]),
        QuizQuestion(question: "Bahan dasar tempe adalah?", answer: "Kedelai", wrong: ["Kacang tanah", "Jagung"]),
        QuizQuestion(question: "Gado-gado terkenal dengan saus apa?", answer: "Saus kacang", wrong: ["Saus tomat", "Saus keju"]),
        QuizQuestion(question: "Sate biasanya dibakar di atas apa?", answer: "Bara arang", wrong: ["Panci kukus", "Microwave"]),
        QuizQuestion(question: "Rendang berasal dari daerah mana?", answer: "Minangkabau", wrong: ["Betawi", "Bali"]),
        QuizQuestion(question: "Kopi Gayo berasal dari provinsi mana?", answer: "Aceh", wrong: ["Papua", "Jawa Barat"]),
        QuizQuestion(question: "Serabi biasanya dibuat dari bahan apa?", answer: "Tepung beras dan santan", wrong: ["Tepung terigu dan telur", "Kacang hijau"]),
        QuizQuestion(question: "Warna hijau pada cendol berasal dari?", answer: "Daun pandan", wrong: ["Daun jeruk", "Daun kemangi"]),
        QuizQuestion(question: "Bakpia berasal dari kota mana?", answer: "Yogyakarta", wrong: ["Semarang", "Surabaya"]),
        QuizQuestion(question: "Ketupat dibungkus dengan daun apa?", answer: "Janur", wrong: ["Daun pisang", "Daun jati"]),
        QuizQuestion(question: "Telur asin biasanya direndam dalam apa?", answer: "Larutan garam", wrong: ["Air gula", "Cuka"]),
        QuizQuestion(question: "Kerak telor adalah makanan khas dari kota mana?", answer: "Jakarta", wrong: ["Medan", "Makassar"]),
        QuizQuestion(question: "Pempek paling terkenal berasal dari kota mana?", answer: "Palembang", wrong: ["Padang", "Pekanbaru"]),
        QuizQuestion(question: "Gudeg khas dari kota mana?", answer: "Yogyakarta", wrong: ["Solo", "Bogor"]),
        QuizQuestion(question: "Klepon isinya apa?", answer: "Gula merah", wrong: ["Selai stroberi", "Cokelat"]),
        QuizQuestion(question: "Getuk terbuat dari bahan utama apa?", answer: "Singkong", wrong: ["Ubi jalar", "Pisang"]),
        QuizQuestion(question: "Rujak cingur berasal dari kota mana?", answer: "Surabaya", wrong: ["Bandung", "Medan"]),
        QuizQuestion(question: "Bumbu dasar nasi goreng biasanya apa?", answer: "Bawang merah dan bawang putih", wrong: ["Jahe saja", "Vanili"])
    ]
}
