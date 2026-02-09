

CREATE VIEW [dbo].[Beta_vw_AddressDetail]
 
AS
SELECT AM.AddressID, AM.Address1, AM.Address2, ZM.ZIPCodeID, ZM.ZIPCode, CITYM.CityID, CITYM.CityName, SM.StateID, SM.StateName, SM.StateShortName, CM.CountryName, 
                  CM.CountryShortName, ZM.Latitude, ZM.Longitude, (CASE WHEN AM.Address1 IS NULL THEN '' ELSE AM.Address1 + ',' END) + (CASE WHEN CITYM.CityName IS NULL 
                  THEN '' ELSE CITYM.CityName + ',' END) + (CASE WHEN SM.StateShortName IS NULL THEN '' ELSE SM.StateShortName + ',' END) + (CASE WHEN ZM.ZIPCode IS NULL 
                  THEN '' ELSE ZM.ZIPCode END) AS FullAddress, CITYM.CityName + ', ' + SM.StateShortName + ', ' + CM.CountryShortName AS MainAddress, 
                  CITYM.CityName + ',' + SM.StateShortName + ' ' + ZM.ZIPCode AS BaseAddress, ZM.CompanyID, RG.RegionName
			   ,CM.CountryID
FROM     dbo.AddressMaster AS AM INNER JOIN
                  dbo.ZIPCodeMaster AS ZM ON AM.ZIPCodeID = ZM.ZIPCodeID LEFT OUTER JOIN
                  dbo.CityMaster AS CITYM ON CITYM.CityID = ZM.CityID LEFT OUTER JOIN
                  dbo.StateMaster AS SM ON SM.StateID = CITYM.StateID LEFT OUTER JOIN
                  dbo.CountryMaster AS CM ON CM.CountryID = SM.CountryID LEFT JOIN 
			   dbo.RegionMaster AS RG WITH(NOLOCK) ON RG.RegionID = SM.RegionID

GO

EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 2, @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'Beta_vw_AddressDetail';


GO

EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane2', @value = N'
End
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'Beta_vw_AddressDetail';


GO

EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane1', @value = N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[40] 4[20] 2[20] 3) )"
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
         Top = -120
         Left = 0
      End
      Begin Tables = 
         Begin Table = "AM"
            Begin Extent = 
               Top = 7
               Left = 48
               Bottom = 168
               Right = 242
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ZM"
            Begin Extent = 
               Top = 168
               Left = 48
               Bottom = 329
               Right = 243
            End
            DisplayFlags = 280
            TopColumn = 4
         End
         Begin Table = "CITYM"
            Begin Extent = 
               Top = 329
               Left = 48
               Bottom = 490
               Right = 242
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "SM"
            Begin Extent = 
               Top = 490
               Left = 48
               Bottom = 651
               Right = 252
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "CM"
            Begin Extent = 
               Top = 651
               Left = 48
               Bottom = 812
               Right = 269
            End
            DisplayFlags = 280
            TopColumn = 0
         End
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
         Table = 1170
         Output = 720
         Append = 1400
         NewValue = 1170
         SortType = 1350
         SortOrder = 1410
         GroupBy = 1350
         Filter = 1350
         Or = 1350
         Or = 1350
         Or = 1350
      End
   End', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'Beta_vw_AddressDetail';


GO

