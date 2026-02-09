CREATE VIEW [dbo].[vw_SickLeaveAct]
AS
SELECT 14761 AS CityID,'East Orange' as SickCity,  NULL AS StateID,null as SickState, '01/06/2015' AS SickleaveStartDate, 90 AS SLAfterDaysOfEmployement, 30 AS DaysafterHours
UNION ALL
SELECT 15021 AS CityID,'Paterson' as SickCity, NULL AS StateID,null as SickState,  '01/07/2015' AS SickleaveStartDate, 90 AS SLAfterDaysOfEmployement, 30 AS DaysafterHours
UNION ALL
SELECT 14859 AS CityID, 'Irvington' as SickCity,NULL AS StateID,null as SickState,  '01/28/2015' AS SickleaveStartDate, 90 AS SLAfterDaysOfEmployement, 30 AS DaysafterHours
UNION ALL
SELECT 15132 AS CityID, 'Trenton' as SickCity,NULL  AS StateID, null as SickState, '03/04/2015' AS SickleaveStartDate, 90 AS SLAfterDaysOfEmployement, 30 AS DaysafterHours
UNION ALL
SELECT 14954 AS CityID, 'Montclair' as SickCity,NULL  AS StateID, null as SickState, '03/04/2015' AS SickleaveStartDate, 90 AS SLAfterDaysOfEmployement, 30 AS DaysafterHours
UNION ALL
SELECT 14864 AS CityID, 'Jersey City' as SickCity,NULL  AS StateID, null as SickState, '01/24/2014' AS SickleaveStartDate, 90 AS SLAfterDaysOfEmployement, 30 AS DaysafterHours
UNION ALL
SELECT 14982 AS CityID, 'Newark' as SickCity,NULL  AS StateID, null as SickState, '05/29/2014' AS SickleaveStartDate, 90 AS SLAfterDaysOfEmployement, 30 AS DaysafterHours
UNION ALL
SELECT 21001 AS CityID, 'Philadelphia' as SickCity,NULL  AS StateID, null as SickState, '05/13/2015' AS SickleaveStartDate, 0 AS SLAfterDaysOfEmployement, 40 AS DaysafterHours
UNION ALL
SELECT 15020 AS CityID, 'Passaic' as SickCity,NULL  AS StateID, null as SickState, '12/31/2014' AS SickleaveStartDate, 90 AS SLAfterDaysOfEmployement, 30 AS DaysafterHours
UNION ALL
SELECT 19617 AS CityID, 'Eugene' as SickCity,NULL  AS StateID, null as SickState, '07/01/2015' AS SickleaveStartDate, 0 AS SLAfterDaysOfEmployement, 30 AS DaysafterHours
UNION ALL
SELECT NULL AS CityID,null as SickCity, 35 AS StateID,'NY' as SickState, '04/01/2014' AS SickleaveStartDate, 120 AS SLAfterDaysOfEmployement, 30 AS DaysafterHours
UNION ALL
SELECT NULL AS CityID,null as SickCity, 7 AS StateID,'CA' as SickState, '04/01/2014' AS SickleaveStartDate, 120 AS SLAfterDaysOfEmployement, 30 AS DaysafterHours
UNION ALL
SELECT NULL AS CityID,null as SickCity, 24 AS StateID, 'MA' as SickState,  '04/01/2014' AS SickleaveStartDate, 120 AS SLAfterDaysOfEmployement, 30 AS DaysafterHours

GO

EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 1, @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vw_SickLeaveAct';


GO

EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane1', @value = N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[26] 4[3] 2[53] 3) )"
      End
      Begin PaneConfiguration = 1
         NumPanes = 3
         Configuration = "(H (1 [50] 4 [25] 3))"
      End
      Begin PaneConfiguration = 2
         NumPanes = 3
         Configuration = "(H (1 [50] 2 [25] 3))"
      End
      Begin PaneConfiguration = 3
         NumPanes = 3
         Configuration = "(H (4 [30] 2 [40] 3))"
      End
      Begin PaneConfiguration = 4
         NumPanes = 2
         Configuration = "(H (1 [56] 3))"
      End
      Begin PaneConfiguration = 5
         NumPanes = 2
         Configuration = "(H (2 [66] 3))"
      End
      Begin PaneConfiguration = 6
         NumPanes = 2
         Configuration = "(H (4 [50] 3))"
      End
      Begin PaneConfiguration = 7
         NumPanes = 1
         Configuration = "(V (3))"
      End
      Begin PaneConfiguration = 8
         NumPanes = 3
         Configuration = "(H (1[56] 4[18] 2) )"
      End
      Begin PaneConfiguration = 9
         NumPanes = 2
         Configuration = "(H (1 [75] 4))"
      End
      Begin PaneConfiguration = 10
         NumPanes = 2
         Configuration = "(H (1[66] 2) )"
      End
      Begin PaneConfiguration = 11
         NumPanes = 2
         Configuration = "(H (4 [60] 2))"
      End
      Begin PaneConfiguration = 12
         NumPanes = 1
         Configuration = "(H (1) )"
      End
      Begin PaneConfiguration = 13
         NumPanes = 1
         Configuration = "(V (4))"
      End
      Begin PaneConfiguration = 14
         NumPanes = 1
         Configuration = "(V (2))"
      End
      ActivePaneConfig = 0
   End
   Begin DiagramPane = 
      Begin Origin = 
         Top = 0
         Left = 0
      End
      Begin Tables = 
      End
   End
   Begin SQLPane = 
   End
   Begin DataPane = 
      Begin ParameterDefaults = ""
      End
   End
   Begin CriteriaPane = 
      Begin ColumnWidths = 11
         Column = 1440
         Alias = 900
         Table = 1176
         Output = 720
         Append = 1400
         NewValue = 1170
         SortType = 1356
         SortOrder = 1416
         GroupBy = 1350
         Filter = 1356
         Or = 1350
         Or = 1350
         Or = 1350
      End
   End
End
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vw_SickLeaveAct';


GO

