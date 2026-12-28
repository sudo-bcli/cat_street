extends RefCounted
## Enemy pools and localized labels share the same sparse IDs as clips and saves.

# Stable IDs from the approved v9 spreadsheet, in zone ID order.
const CAST = [
	[0, 2, 6, 7, 9, 13, 19, 30, 39, 48],
	[1, 4, 18, 24, 27, 29, 33, 38, 42, 43, 46],
	[10, 3, 1, 11, 18, 24, 29, 33, 34, 37, 40, 46, 47],
	[15, 6, 8, 9, 11, 14, 16, 17, 31, 36, 46],
	[21, 4, 5, 12, 16, 17, 20, 22, 23, 37, 43, 44, 45]]

# Review IDs, independent of positions in the legacy art atlas.
const LABELS = {
	0: ["Huh猫", "Huh? Cat", "Huh猫", "Huh 고양이", "Кот Huh", "Gato Huh"],
	1: ["彩虹猫", "Nyan Cat", "ニャンキャット", "냥캣", "Нян-кэт", "Nyan Cat"],
	2: ["啵啵猫", "Pop Cat", "ポップキャット", "팝캣", "Поп-кэт", "Pop Cat"],
	3: ["Maxwell", "Maxwell the Cat", "マックスウェル", "맥스웰", "Максвелл", "Maxwell"],
	4: ["斗笠猫", "Leaf Cloak Cat", "葉っぱのマント猫", "나뭇잎 망토냥", "Кот в плаще из листьев", "Gato con capa de hojas"],
	5: ["波仔", "Bozai", "ボーザイ", "보자이", "Боцзай", "Bozai"],
	6: ["咣当", "Guangdang", "グアンダン", "광당", "Гуандан", "Guangdang"],
	7: ["咔嚓猫", "Crunchy Cat Luna", "カリカリ猫ルナ", "와삭냥 루나", "Хрустящая Луна", "Luna crujiente"],
	8: ["仰头橘猫", "Chin-Up Ginger Cat", "上向き茶トラ", "고개 든 치즈냥", "Рыжик смотрит вверх", "Naranjito mira arriba"],
	9: ["牛奶猫", "Milk Bowl Kitten", "ミルク猫", "우유냥", "Молочный кот", "Gato de la leche"],
	10: ["外星猫", "Alien Cat", "宇宙猫", "외계냥", "Кот-пришелец", "Gato alienígena"],
	11: ["旋转猫 Oiia", "OIIA OIIA Cat", "回転猫 Oiia", "회전냥 Oiia", "Кот-юла Oiia", "Gato giratorio Oiia"],
	12: ["跳舞三猫", "Three Kittens Dancing", "踊る猫トリオ", "댄스냥 삼총사", "Танцующее трио", "Trío bailarín"],
	13: ["键盘猫", "Keyboard Cat", "キーボード猫", "키보드냥", "Кот-пианист", "Gato pianista"],
	14: ["香蕉猫", "Sad Banana Cat", "バナナ猫", "바나나냥", "Кот-банан", "Gato banana"],
	15: ["咳嗽猫", "Coughing Cat", "せきこむ猫", "콜록냥", "Кашляющий кот", "Gato con tos"],
	16: ["耳机猫", "CatJAM", "ヘッドホン猫 CatJAM", "헤드폰냥 CatJAM", "CatJAM", "CatJAM"],
	17: ["哈气猫", "Hissing Cat", "シャー猫", "하악냥", "Шипящий кот", "Gato que bufa"],
	18: ["俯冲猫", "Pouncing Cat", "急降下猫", "급강하냥", "Пикирующий кот", "Gato en picado"],
	19: ["沙拉猫", "Smudge the Cat", "サラダ猫スマッジ", "샐러드냥 스머지", "Смадж", "Smudge"],
	20: ["Yapapa 猫", "Yapapa Cat", "ヤパパ猫", "야파파냥", "Кот Япапа", "Gato Yapapa"],
	21: ["耄耋", "Maodie", "マオディエ", "마오뎨", "Маоде", "Maodie"],
	22: ["大开门 · 萝卜纸巾", "Dakaimen", "ダーカイメン", "다카이먼", "Дакаймэнь", "Dakaimen"],
	23: ["眉姐 · 顶瓜", "Meijie", "メイジェ", "메이제", "Мэйцзе", "Meijie"],
	24: ["长耳扁脸猫", "Flat-Face Cat", "長耳ぺたんこ猫", "긴귀 납작냥", "Ушастый кот", "Gato chato orejudo"],
	27: ["站立胖猫", "Dancing Chonk", "踊るぽっちゃり猫", "춤추는 뚱냥", "Танцующий толстяк", "Gordito bailarín"],
	29: ["毛巾奶猫", "Kitten in a Towel", "タオルの子猫", "수건 속 아깽이", "Котёнок в полотенце", "Gatito en toalla"],
	30: ["拍背猫", "Back-Pat Cat", "背中トントン猫", "등 토닥냥", "Хлоп по спинке", "Palmaditas"],
	31: ["仰天举爪猫", "Paws-Up Screaming Cat", "両手を挙げる猫", "만세냥", "Лапки вверх", "¡Patitas arriba!"],
	33: ["捂耳银猫", "Ear-Covering Kitten", "耳をふさぐ銀猫", "귀 막은 은빛냥", "Лапки на ушах", "Orejas tapadas"],
	34: ["红光瞪眼猫", "Red Glare Cat", "赤目ビーム猫", "레이저 눈냥", "Кот с лазерами", "Gato de ojos láser"],
	36: ["吐舌煤球", "Blep Kitten", "舌ペロ黒猫", "메롱 까만냥", "Уголёк с язычком", "Carbón y su lengüita"],
	37: ["指天舞猫", "Disco Cat", "ディスコ猫", "디스코냥", "Диско-кот", "Gato disco"],
	38: ["敲碗猫", "Hungry Cat", "お皿をたたく猫", "밥그릇 통통냥", "Кот с миской", "Gato del cuenco"],
	39: ["开车猫", "Cat Driving a Car", "ドライブ猫", "운전냥", "Кот за рулём", "Gato al volante"],
	40: ["斜眼橘猫", "Squinting Orange Cat", "横目の茶トラ", "곁눈질 치즈냥", "Рыжик с прищуром", "Mirada de reojo"],
	42: ["蓝帽舞猫", "Blue Beanie Cat", "青帽子の踊り猫", "파란 모자 댄스냥", "Танцор в кепке", "Bailarín de gorra azul"],
	43: ["草裙舞猫", "Hula Cat", "フラダンス猫", "훌라냥", "Кот танцует хулу", "Gato bailarín de hula"],
	44: ["瘫坐震惊猫", "Shocked Tabby", "腰抜かし猫", "깜짝 놀란 냥이", "Кот в шоке", "Gato atónito"],
	45: ["抱爪飞机耳", "Airplane Ears Cat", "おねだりイカ耳猫", "두 손 모은 비행기 귀", "Ушки самолётиком", "Orejas de avión"],
	46: ["干呕白猫", "Gagging Cat", "えずく白猫", "헛구역질 흰냥", "Кот с тошнотой", "Gato con arcadas"],
	47: ["项圈夜猫", "Night Shift Cat", "首輪の夜猫", "목걸이 밤냥", "Ночной кот", "Gato nocturno"],
	48: ["仰头橘猫 · 全身版", "Looking Up Cat", "上向き茶トラ・全身", "고개 든 치즈냥 · 전신", "Рыжик в полный рост", "Naranjito al completo"]
}
