using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace UP
{
    /// <summary>
    /// Логика взаимодействия для App.xaml
    /// </summary>
    public partial class App : Application
    {
        public const string AdminRole = "Администратор";
        public const string ManagerRole = "Менеджер";
        public const string ClientRole = "Авторизированный клиент";

        public static Users CurrentUser { get; set; }

        public static bool IsAdmin => CurrentUser != null && CurrentUser.Roles.RoleName == AdminRole;

        public static bool IsManager => CurrentUser != null && CurrentUser.Roles.RoleName == ManagerRole;

        public static bool CanSearch => IsAdmin || IsManager;

        public static string UserName => CurrentUser == null ? "Гость" : CurrentUser.FullName;
    }

}
