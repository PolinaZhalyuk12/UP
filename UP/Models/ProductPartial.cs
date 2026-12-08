using System;
using System.IO;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace UP
{
    public partial class Products
    {
        public string Title => this.Categories?.CategoryName + " | " + this.ProductName;

        public string DescriptionText => "Описание товара: " + this.Description;

        public string ManufacturerText => "Производитель: " + this.Manufacturers?.ManufacturerName;

        public string SupplierText => "Поставщик: " + this.Suppliers?.SupplierName;

        public string UnitText => "Единица измерения: " + this.Units?.UnitName;

        public string StockText => "Количество на складе: " + this.Stock;

        public decimal FinalPrice => Math.Round(this.Price * (100 - this.Discount) / 100, 2);

        public string OldPriceText => this.Price.ToString("N2") + " руб.";

        public string FinalPriceText => FinalPrice.ToString("N2") + " руб.";

        public Visibility OldPriceVisibility => this.Discount > 0 ? Visibility.Visible : Visibility.Collapsed;

        public string DiscountText => this.Discount.ToString("0.##") + "%";

        public Visibility DeleteVisibility => App.IsAdmin ? Visibility.Visible : Visibility.Collapsed;

        // Свойство для привязки в XAML. Всегда возвращает картинку или заглушку.
        public BitmapImage PhotoImage
        {
            get
            {
                // 1. Пытаемся загрузить картинку по пути из БД
                var img = LoadImage(this.Photo);

                // 2. Если не получилось (файла нет или путь битый) — грузим заглушку
                if (img == null)
                {
                    img = LoadImage(PlaceholderPath);
                }

                // 3. Если даже заглушки нет (что маловероятно) — возвращаем null (будет пустой квадрат)
                return img;
            }
        }

        public Brush RowBackground
        {
            get
            {
                if (this.Stock <= 0)
                {
                    return Brushes.LightBlue;
                }
                if (this.Discount > 17)
                {
                    return (Brush)new BrushConverter().ConvertFrom("#FFDEAD");
                }
                return Brushes.White;
            }
        }

        public const string PlaceholderPath = "Images/picture.png";
        public const string ProductsFolder = "Images/products";

        private const double MaxPhotoWidth = 300;
        private const double MaxPhotoHeight = 200;

        // Возвращает полный путь к файлу на диске (в папке bin\Debug)
        public static string GetFullPath(string relativePath)
        {
            if (string.IsNullOrWhiteSpace(relativePath)) return string.Empty;

            // Заменяем прямые слеши на обратные для Windows и убираем лишние в начале
            relativePath = relativePath.Replace('/', '\\').TrimStart('\\');

            // Собираем путь: bin\Debug\ + Images\products\2G3280.jpg
            return Path.Combine(AppDomain.CurrentDomain.BaseDirectory, relativePath);
        }

        public static BitmapImage LoadImage(string relativePath)
        {
            // 1. Очищаем путь от невидимых пробелов
            if (relativePath != null)
            {
                relativePath = relativePath.Trim();
            }

            // 2. Если путь пустой — сразу выходим (заглушку подставит свойство PhotoImage)
            if (string.IsNullOrWhiteSpace(relativePath))
            {
                return null;
            }

            string fullPath = GetFullPath(relativePath);

            // 3. Если файла физически нет — возвращаем null
            if (!File.Exists(fullPath))
            {
                System.Diagnostics.Debug.WriteLine($"Файл не найден: {fullPath}");
                return null;
            }

            try
            {
                var image = new BitmapImage();
                image.BeginInit();

                // 4. КРИТИЧЕСКИ ВАЖНО: отключаем кэширование WPF
                image.CreateOptions = BitmapCreateOptions.IgnoreImageCache;

                image.UriSource = new Uri(fullPath, UriKind.Absolute);
                image.CacheOption = BitmapCacheOption.OnLoad;
                image.EndInit();
                image.Freeze();
                return image;
            }
            catch (Exception ex)
            {
                // Если картинка повреждена или не читается
                System.Diagnostics.Debug.WriteLine($"Ошибка загрузки {relativePath}: {ex.Message}");
                return null;
            }
        }

        public static string SavePhoto(string sourceFile)
        {
            var source = new BitmapImage();
            source.BeginInit();
            source.CacheOption = BitmapCacheOption.OnLoad;
            source.UriSource = new Uri(sourceFile);
            source.EndInit();

            double scale = Math.Min(MaxPhotoWidth / source.PixelWidth, MaxPhotoHeight / source.PixelHeight);
            BitmapSource result = source;
            if (scale < 1)
            {
                result = new TransformedBitmap(source, new ScaleTransform(scale, scale));
            }

            string folder = GetFullPath(ProductsFolder);
            Directory.CreateDirectory(folder);

            string fileName = Guid.NewGuid().ToString("N") + ".jpg";
            var encoder = new JpegBitmapEncoder();
            encoder.QualityLevel = 90;
            encoder.Frames.Add(BitmapFrame.Create(result));
            using (var stream = new FileStream(Path.Combine(folder, fileName), FileMode.Create))
            {
                encoder.Save(stream);
            }

            return ProductsFolder + "/" + fileName;
        }

        public static void DeletePhoto(string relativePath)
        {
            if (string.IsNullOrWhiteSpace(relativePath))
            {
                return;
            }

            try
            {
                string fullPath = GetFullPath(relativePath);
                if (File.Exists(fullPath))
                {
                    File.Delete(fullPath);
                }
            }
            catch (IOException)
            {
                // Игнорируем ошибку, если файл занят
            }
        }
    }
}