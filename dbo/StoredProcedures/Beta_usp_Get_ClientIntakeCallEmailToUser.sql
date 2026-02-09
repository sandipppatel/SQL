CREATE PROCEDURE [Beta_usp_Get_ClientIntakeCallEmailToUser]
-- =============================================
-- Author		: Nehal Thakkar
-- Create date	: 02/25/2022
-- Description	: Get Selected RequirementStatusUpdate for individual 
-- exec Beta_usp_Get_ClientIntakeCallEmailToUser '90857,91894,91667,91296'
--45897,45898,
-- =============================================
 @RequirementIDs varchar(max)=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON; 
		DECLARE @tblType TABLE
        (
          rowId INT,
          RequirementID INT
        )

		INSERT INTO @tblType
		SELECT *
		FROM DelimitedSplit8K(@RequirementIDs, ',')

		CREATE Table #TempClientIntakeCallEmail(RequirementID int,
												RequirementCode varchar(max),
												ClientName varchar(max),
												StatusName varchar(max),
												LatestStatusLog varchar(max),
												DirectorServiceDelivery varchar(max),
												ServiceDeliveryManager varchar(max),
												TeamLead varchar(max),
												AccountManager varchar(max),
												ResourceCoordinator varchar(max),
												RequirementManager varchar(max),
												PrimaryRecruiter varchar(max),
												SecondaryRecruiter varchar(max),
												[r1] int,
												[r2] int,
												[r3] int,
												[r4] int,
												[r5] int,
												[r6] int,
												[r7] int,
												[r8] int,
												)

		;With CTE1 As
		(
		SELECT	RM.RequirementID,
				RM.RequirementCode,
				CM.ClientName,
				SM.StatusName,
				LatestStatusLog = (SELECT TOP 1 RSCT.Comment 
									FROM [dbo].[RequirementStatusCommentTxn] RSCT 
									WHERE RSCT.RequirementID = tb.RequirementID
									GROUP BY RSCT.RequirementStatusCommentTxnID, RSCT.Comment 
									ORDER BY MAX(CreatedDate) DESC),
				ISNULL(DirectorServiceDelivery.UserEmail,'') 'DirectorServiceDelivery',
				ISNULL(ServiceDeliveryManager.UserEmail,'') As ServiceDeliveryManager,
				ISNULL(TeamLead.UserEmail,'') As TeamLead,
				ISNULL(AccountManager.UserEmail,'') As AccountManager,
				ISNULL(ResourceCoordinator.UserEmail,'') As ResourceCoordinator,
				ISNULL(RequirementManager.UserEmail,'') As RequirementManager,
				PrimaryRecruiter = STUFF((SELECT CASE WHEN IsPrimary = 1 THEN UM.UserEmail ELSE '' END 
										  FROM RequirementAssignTxn RASTXN WITH (NOLOCK) 
											INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RASTXN.USERID 
										  WHERE RASTXN.IsRequirementAssignedActive = 1 
												AND RASTXN.RequirementID = tb.RequirementID
										  ORDER BY IsPrimary DESC FOR XML PATH('')),1,0,''),
				SecondaryRecruiter = STUFF((SELECT CASE WHEN IsPrimary = 0 THEN UM.UserEmail + ';' ELSE '' END 
											FROM RequirementAssignTxn RASTXN WITH (NOLOCK) 
												INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RASTXN.USERID 
											WHERE RASTXN.IsRequirementAssignedActive = 1 
												AND RASTXN.RequirementID = tb.RequirementID
											ORDER BY IsPrimary DESC FOR XML PATH('')),1,0,'')--,
											--[r1] = ROW_NUMBER() OVER(PARTITION BY ISNULL(DirectorServiceDelivery.UserEmail,'') ORDER BY ISNULL(DirectorServiceDelivery.UserEmail,''))
		FROM [dbo].[RequirementMaster] RM WITH (NOLOCK)
			INNER JOIN @tblType tb ON tb.RequirementID = RM.RequirementID
			INNER JOIN ClientMaster CM ON CM.ClientID = RM.ClientID
			LEFT OUTER JOIN [dbo].[RequirementStatusTxn] RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
			LEFT OUTER JOIN [dbo].[StatusMaster] SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
			LEFT OUTER JOIN [dbo].[RequirementUserTxn] RUTXN WITH (NOLOCK) ON RUTXN.RequirementID = RM.RequirementID
			LEFT OUTER JOIN [dbo].[UserMaster] DirectorServiceDelivery WITH (NOLOCK) ON DirectorServiceDelivery.UserID = RUTXN.DSDID
			LEFT OUTER JOIN [dbo].[UserMaster] ServiceDeliveryManager WITH (NOLOCK) ON ServiceDeliveryManager.UserID = RUTXN.SDMID
			LEFT OUTER JOIN [dbo].[UserMaster] TeamLead WITH (NOLOCK) ON TeamLead.UserID = RUTXN.TeamLead
			LEFT OUTER JOIN [dbo].[UserMaster] AccountManager WITH (NOLOCK) ON AccountManager.UserID = RUTXN.AccountManager
			LEFT OUTER JOIN [dbo].[UserMaster] ResourceCoordinator WITH (NOLOCK) ON ResourceCoordinator.UserID = RUTXN.ResourceCoordinator
			LEFT OUTER JOIN [dbo].[UserMaster] RequirementManager WITH (NOLOCK) ON RequirementManager.UserID = RUTXN.RequirementManager
		GROUP BY  tb.RequirementID, 
			RM.RequirementID, 
			RM.RequirementCode, 
			CM.ClientName,
			SM.StatusName, 
			DirectorServiceDelivery.UserEmail,
			ServiceDeliveryManager.UserEmail, 
			TeamLead.UserEmail, 
			AccountManager.UserEmail, 
			ResourceCoordinator.UserEmail, 
			RequirementManager.UserEmail
			)
			SELECT * FROM CTE1 -- For count (on coding side) if records are there in CTE.

		INSERT INTO #TempClientIntakeCallEmail
			SELECT	RM.RequirementID,
				RM.RequirementCode,
				CM.ClientName,
				SM.StatusName,
				(SELECT TOP 1 RSCT.Comment 
									FROM [dbo].[RequirementStatusCommentTxn] RSCT 
									WHERE RSCT.RequirementID = tb.RequirementID
									GROUP BY RSCT.RequirementStatusCommentTxnID, RSCT.Comment 
									ORDER BY MAX(CreatedDate) DESC) As LatestStatusLog,
				ISNULL(DirectorServiceDelivery.UserEmail,'') 'DirectorServiceDelivery',
				ISNULL(ServiceDeliveryManager.UserEmail,'') As ServiceDeliveryManager,
				ISNULL(TeamLead.UserEmail,'') As TeamLead,
				ISNULL(AccountManager.UserEmail,'') As AccountManager,
				ISNULL(ResourceCoordinator.UserEmail,'') As ResourceCoordinator,
				ISNULL(RequirementManager.UserEmail,'') As RequirementManager,
				ISNULL(STUFF((SELECT CASE WHEN IsPrimary = 1 THEN UM.UserEmail ELSE '' END 
										  FROM RequirementAssignTxn RASTXN WITH (NOLOCK) 
											INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RASTXN.USERID 
										  WHERE RASTXN.IsRequirementAssignedActive = 1 
												AND RASTXN.RequirementID = tb.RequirementID
										  ORDER BY IsPrimary DESC FOR XML PATH('')),1,0,''),'') As PrimaryRecruiter,
				ISNULL(STUFF((SELECT CASE WHEN IsPrimary = 0 THEN UM.UserEmail + ';' ELSE '' END 
											FROM RequirementAssignTxn RASTXN WITH (NOLOCK) 
												INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RASTXN.USERID 
											WHERE RASTXN.IsRequirementAssignedActive = 1 
												AND RASTXN.RequirementID = tb.RequirementID
											ORDER BY IsPrimary DESC FOR XML PATH('')),1,0,''),'') As SecondaryRecruiter,
				[r1] = ROW_NUMBER() OVER(PARTITION BY ISNULL(DirectorServiceDelivery.UserEmail,'') ORDER BY ISNULL(DirectorServiceDelivery.UserEmail,'')),
				[r2] = ROW_NUMBER() OVER(PARTITION BY ISNULL(ServiceDeliveryManager.UserEmail,'') ORDER BY ISNULL(ServiceDeliveryManager.UserEmail,'')),
				[r3] = ROW_NUMBER() OVER(PARTITION BY ISNULL(TeamLead.UserEmail,'') ORDER BY ISNULL(TeamLead.UserEmail,'')),
				[r4] = ROW_NUMBER() OVER(PARTITION BY ISNULL(AccountManager.UserEmail,'') ORDER BY ISNULL(AccountManager.UserEmail,'')),
				[r5] = ROW_NUMBER() OVER(PARTITION BY ISNULL(ResourceCoordinator.UserEmail,'') ORDER BY ISNULL(ResourceCoordinator.UserEmail,'')),
				[r6] = ROW_NUMBER() OVER(PARTITION BY ISNULL(RequirementManager.UserEmail,'') ORDER BY ISNULL(RequirementManager.UserEmail,'')),
				[r7] = ROW_NUMBER() OVER(PARTITION BY ISNULL(STUFF((SELECT CASE WHEN IsPrimary = 1 THEN UM.UserEmail ELSE '' END 
										  FROM RequirementAssignTxn RASTXN WITH (NOLOCK) 
											INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RASTXN.USERID 
										  WHERE RASTXN.IsRequirementAssignedActive = 1 
												AND RASTXN.RequirementID = tb.RequirementID
										  ORDER BY IsPrimary DESC FOR XML PATH('')),1,0,''),'') ORDER BY ISNULL(STUFF((SELECT CASE WHEN IsPrimary = 1 THEN UM.UserEmail ELSE '' END 
										  FROM RequirementAssignTxn RASTXN WITH (NOLOCK) 
											INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RASTXN.USERID 
										  WHERE RASTXN.IsRequirementAssignedActive = 1 
												AND RASTXN.RequirementID = tb.RequirementID
										  ORDER BY IsPrimary DESC FOR XML PATH('')),1,0,''),'')),
				[r8] = ROW_NUMBER() OVER(PARTITION BY ISNULL(STUFF((SELECT CASE WHEN IsPrimary = 0 THEN UM.UserEmail ELSE '' END 
										  FROM RequirementAssignTxn RASTXN WITH (NOLOCK) 
											INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RASTXN.USERID 
										  WHERE RASTXN.IsRequirementAssignedActive = 1 
												AND RASTXN.RequirementID = tb.RequirementID
										  ORDER BY IsPrimary DESC FOR XML PATH('')),1,0,''),'') ORDER BY ISNULL(STUFF((SELECT CASE WHEN IsPrimary = 0 THEN UM.UserEmail ELSE '' END 
										  FROM RequirementAssignTxn RASTXN WITH (NOLOCK) 
											INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RASTXN.USERID 
										  WHERE RASTXN.IsRequirementAssignedActive = 1 
												AND RASTXN.RequirementID = tb.RequirementID
										  ORDER BY IsPrimary DESC FOR XML PATH('')),1,0,''),''))
		FROM [dbo].[RequirementMaster] RM WITH (NOLOCK)
			INNER JOIN @tblType tb ON tb.RequirementID = RM.RequirementID
			INNER JOIN ClientMaster CM ON RM.ClientID = CM.ClientID
			LEFT OUTER JOIN [dbo].[RequirementStatusTxn] RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
			LEFT OUTER JOIN [dbo].[StatusMaster] SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
			LEFT OUTER JOIN [dbo].[RequirementUserTxn] RUTXN WITH (NOLOCK) ON RUTXN.RequirementID = RM.RequirementID
			LEFT OUTER JOIN [dbo].[UserMaster] DirectorServiceDelivery WITH (NOLOCK) ON DirectorServiceDelivery.UserID = RUTXN.DSDID
			LEFT OUTER JOIN [dbo].[UserMaster] ServiceDeliveryManager WITH (NOLOCK) ON ServiceDeliveryManager.UserID = RUTXN.SDMID
			LEFT OUTER JOIN [dbo].[UserMaster] TeamLead WITH (NOLOCK) ON TeamLead.UserID = RUTXN.TeamLead
			LEFT OUTER JOIN [dbo].[UserMaster] AccountManager WITH (NOLOCK) ON AccountManager.UserID = RUTXN.AccountManager
			LEFT OUTER JOIN [dbo].[UserMaster] ResourceCoordinator WITH (NOLOCK) ON ResourceCoordinator.UserID = RUTXN.ResourceCoordinator
			LEFT OUTER JOIN [dbo].[UserMaster] RequirementManager WITH (NOLOCK) ON RequirementManager.UserID = RUTXN.RequirementManager
		
			SELECT 
				RequirementID,
				RequirementCode,
				StatusName,
				LatestStatusLog,
				[DirectorServiceDelivery],      --= CASE WHEN [r1] = 1 THEN [DirectorServiceDelivery] ELSE '' END,
				[r1]
			FROM #TempClientIntakeCallEmail A
			WHERE (DirectorServiceDelivery <> '' AND DirectorServiceDelivery IS NOT NULL)
			ORDER BY A.DirectorServiceDelivery, [r1]

			--DECLARE @SDMRowCnt INT
			--SELECT @SDMRowCnt = COUNT([r2]) FROM #TempClientIntakeCallEmail

			SELECT 
				RequirementID,
				RequirementCode,
				StatusName,
				LatestStatusLog,
				[ServiceDeliveryManager],      --= CASE WHEN [r2] = 1 THEN [ServiceDeliveryManager] ELSE '' END,
				[r2] 
			FROM #TempClientIntakeCallEmail B
			WHERE (ServiceDeliveryManager <> '' AND ServiceDeliveryManager IS NOT NULL) 
			ORDER BY B.ServiceDeliveryManager,  [r2] 

			--SELECT 
			--	RequirementCode,
			--	StatusName,
			--	LatestStatusLog,
			--	[ServiceDeliveryManager]      = CASE WHEN [r2] = 1 THEN [ServiceDeliveryManager] ELSE '' END,
			--	[r2],
			--	DENSE_RANK() OVER(ORDER BY [ServiceDeliveryManager])
			--FROM #TempClientIntakeCallEmail B
			--WHERE (ServiceDeliveryManager <> '' AND ServiceDeliveryManager IS NOT NULL) 
			--ORDER BY B.ServiceDeliveryManager, B.RequirementCode, B.StatusName, B.LatestStatusLog, [r2]



			
			--SELECT  
			--@SDMRowCnt = COUNT([r2]) FROM #TempClientIntakeCallEmail
			--WHERE (ServiceDeliveryManager = '' OR ServiceDeliveryManager IS NULL)
			
			
			--WHILE @Counter <= @SDMRowCnt
			--BEGIN 
			--	PRINT 'The counter value is = ' + CONVERT(VARCHAR,@Counter)
			--	SET @Counter  = @Counter  + 1
			--END

			--WHILE ( @Counter <= 10)
			--BEGIN
			--	PRINT 'The counter value is = ' + CONVERT(VARCHAR,@Counter)
			--	SET @Counter  = @Counter  + 1
			--END





			SELECT 
				RequirementID,
				RequirementCode,
				StatusName,
				LatestStatusLog,
				[TeamLead],     -- = CASE WHEN [r3] = 1 THEN [TeamLead] ELSE '' END,
				[r3]
			FROM #TempClientIntakeCallEmail C
			WHERE (TeamLead <> '' AND TeamLead IS NOT NULL)
			ORDER BY C.TeamLead, [r3]

			SELECT 
				RequirementID,
				RequirementCode,
				StatusName,
				LatestStatusLog,
				[AccountManager],     -- = CASE WHEN [r4] = 1 THEN [AccountManager] ELSE '' END,
				[r4]
			FROM #TempClientIntakeCallEmail D
			WHERE (AccountManager <> '' AND AccountManager IS NOT NULL)
			ORDER BY D.AccountManager, [r4]

			SELECT 
				RequirementID,
				RequirementCode,
				StatusName,
				LatestStatusLog,
				[ResourceCoordinator],  --    = CASE WHEN [r5] = 1 THEN [ResourceCoordinator] ELSE '' END,
				[r5]
			FROM #TempClientIntakeCallEmail E
			WHERE (ResourceCoordinator <> '' AND ResourceCoordinator IS NOT NULL)
			ORDER BY  E.ResourceCoordinator, [r5]

			SELECT 
				RequirementID,
				RequirementCode,
				StatusName,
				LatestStatusLog,
				[RequirementManager],  --    = CASE WHEN [r6] = 1 THEN [RequirementManager] ELSE '' END,
				[r6]
			FROM #TempClientIntakeCallEmail F
			WHERE (RequirementManager <> '' AND RequirementManager IS NOT NULL)
			ORDER BY F.RequirementManager,  [r6]

			SELECT 
				RequirementID,
				RequirementCode,
				StatusName,
				LatestStatusLog,
				[PrimaryRecruiter],  --    = CASE WHEN [r7] = 1 THEN [PrimaryRecruiter] ELSE '' END,
				[r7]
			FROM #TempClientIntakeCallEmail G
			WHERE (PrimaryRecruiter <> '' AND PrimaryRecruiter IS NOT NULL)
			ORDER BY G.PrimaryRecruiter,  [r7]

			SELECT 
				RequirementID,
				RequirementCode,
				StatusName,
				LatestStatusLog,
				[SecondaryRecruiter],    --  = CASE WHEN [r8] = 1 THEN [SecondaryRecruiter] ELSE '' END,
				[r8]
			FROM #TempClientIntakeCallEmail H
			WHERE (SecondaryRecruiter <> '' AND SecondaryRecruiter IS NOT NULL)
			ORDER BY H.SecondaryRecruiter,  [r8]

			DROP TABLE #TempClientIntakeCallEmail
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

