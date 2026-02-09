
CREATE PROCEDURE [dbo].[Beta_Usp_AdminClub_EmailSent] 
/*
Author		: Nehal
Created On	: 01/14/2022
Description	: AdminClubHeader EmailSent details...............
Parameters	:	Exec Usp_AdminClub_EmailSent 1,20000,'01/01/2022','01/31/2022',1, 0, 1,1078,3,'""','""',0,0 
*/
	@PageNo INT = 1
	,@PageSize INT = 20
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID INT = 1	
	,@ClientAccountTypeID INT=0
	,@CompanyID INT=0
	,@LogInUserID INT=0
	--Admin/Club parameter
	,@ClubID INT=0
	,@ClientIDs VARCHAR(2000) = NULL
	,@UserIDs VARCHAR(2000) = NULL
	,@RoleID INT = 0
	,@MSPMasterID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110
		
		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID

		IF @PageSize IS NULL
		BEGIN
			SET @PageSize = 20
		END
		
		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize 

		
		IF @StartDate IS NULL
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			END

		IF @EndDate IS NULL
			BEGIN
				SET @EndDate = GETDATE()
			END;

	 	--START Admin/Club parameter
		IF @ClubID=0
			BEGIN
				SET @ClubID=NULL
			END

		IF @ClientIDs = '' OR @ClientIDs = '""'
			BEGIN
				SET @ClientIDs = null;
			END
		DECLARE @IsClient INT=0
        IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')
			BEGIN
				SET	@IsClient = 1;
			END
		
		IF @UserIDs = ''
			BEGIN
				SET @UserIDs = null;
			END
		DECLARE @UserTemp TABLE (UserID INT );
		IF @UserIDs IS NOT NULL AND @UserIDs <> '' AND @UserIDs <> '""'
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT Data FROM DBO.Split(@UserIDs, ',')							  
            END;
		ELSE IF @RoleID>0
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT DISTINCT UM.UserID
				FROM UserMaster UM WITH (NOLOCK) 
					INNER JOIN RoleMaster RM WITH (NOLOCK) 
						ON RM.RoleID=UM.RoleID
				WHERE UM.CompanyID= @CompanyID
					AND (((@RoleID = 2) AND (UM.RoleID IN (2,21,29,33,34) OR  UM.userID=444)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
					OR ((@RoleID = 11) AND UM.RoleID IN (11,12,28,30))--Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
					OR ((@RoleID = 14) AND UM.RoleID IN (13,14)) -- Team Leader,Assistance Team Lead
					OR ((@RoleID = 10) AND UM.RoleID IN (10,31,32,37)) --Search Associate,Sr. Search Associate,Jr. Search Associate,Search Associate Team Lead
					OR ((@RoleID=8)	AND UM.RoleID in (8,35,36))--Recruiter,Sr. Recruiter,Jr. Recruiter
					)
					AND um.IsActive=1					
			END
		ELSE 
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE IsActive=1	
			END

		IF @MSPMasterID=0
			BEGIN
				SET @MSPMasterID=NULL
			END
		--END

		IF @ClientAccountTypeID=0
			BEGIN
				SET @ClientAccountTypeID=NULL
			END

		IF @LocationID=0
			BEGIN
				SET @LocationID=1
			END

		CREATE Table #TempClientAccountRequirmentForES(RequirementID int)
		CREATE Table #UserByLocation(UserID int)

		IF @LocationID = 1
			BEGIN
				INSERT INTO #UserByLocation
					SELECT UserID FROM UserMaster WITH(NOLOCK)
			END
		ELSE
			BEGIN
				INSERT INTO #UserByLocation
					SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE LocationID=@LocationID
			END

		INSERT INTO #TempClientAccountRequirmentForES
				SELECT distinct RM.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK) 
						INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
						--For Filters--
					LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID
					LEFT JOIN RequirementUserTxn RT WITH(NOLOCK) ON RT.RequirementID=RM.RequirementID
					LEFT JOIN RequirementAssignTxn RAT WITH(NOLOCK) ON RAT.RequirementID=RM.RequirementID
					WHERE CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	
					AND  ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
									(select RequirementID FROM RequirementAssignTxn a 
										INNER JOIN @UserTemp amuser ON amuser.UserID= a.UserID
										WHERE a.RequirementID = RM.RequirementID  AND a.IsRequirementAssignedActive=1 and a.UserID = @LogInUserID
										union select RequirementID FROM RequirementUserTxn a 
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.TeamLead
												WHERE a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a 
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.AccountManager
												WHERE a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.SDMID
												WHERE a.RequirementID = RM.RequirementID and a.SDMID = @LogInUserID
										union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.DSDID
												WHERE a.RequirementID = RM.RequirementID and a.DSDID = @LogInUserID
										)
									)
								))))
							--For Filters--
				AND CM.ClubID=ISNULL(@ClubID, CM.ClubID)
				AND ((@IsClient=0 AND 1 = 1) 
					OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
					)
				AND CLIENT.MSPMasterID=ISNULL(@MSPMasterID,CLIENT.MSPMasterID)
				AND (((@RoleID = 0) AND (1=1)) OR ((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
						OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
						OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
						OR ((@RoleID=8)	AND RAT.UserID IN(SELECT UserID FROM @UserTemp) )
					)

		CREATE NONCLUSTERED INDEX [IX_#TempClientAccountRequirment_ForES]
				ON #TempClientAccountRequirmentForES ([RequirementID])
	
		IF OBJECT_ID('tempdb..#TempResult') IS NOT NULL
			BEGIN
				DROP TABLE #TempResult;
            END;
		IF OBJECT_ID('tempdb..#FinalResult') IS NOT NULL
			BEGIN
				DROP TABLE #FinalResult;
            END;
			
		CREATE TABLE #FinalResult(EmailToCandidateID INT,cnt int);
		CREATE TABLE #TempResult(EmailToCandidateID INT);

		INSERT INTO #TempResult(EmailToCandidateID)
		SELECT ETC.EmailToCandidateID
		FROM EmailToCandidate ETC WITH (NOLOCK)		
			INNER JOIN RequirementMaster RM WITH (NOLOCK) ON ETC.RequirementID=RM.RequirementID 
			INNER JOIN #TempClientAccountRequirmentForES CAR WITH (NOLOCK) ON CAR.RequirementID=RM.RequirementID
			INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = ETC.UserID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
		WHERE ETC.CompanyID=@CompanyID
			AND ETC.EmailSentTypeID = 2 
			AND CAST( EmailSentDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, EmailSentDate) AS DATE)
			AND CAST(ISNULL(@EndDate, EmailSentDate) AS DATE)
		UNION 
		SELECT  ETC.EmailToCandidateID
		FROM ArchiveDBData.Sourcepros.EmailToCandidate ETC WITH (NOLOCK)		
			INNER JOIN RequirementMaster RM WITH (NOLOCK) ON ETC.RequirementID=RM.RequirementID 
			INNER JOIN #TempClientAccountRequirmentForES CAR WITH (NOLOCK) ON CAR.RequirementID=RM.RequirementID
			INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = ETC.UserID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
		WHERE ETC.CompanyID=@CompanyID
			AND ETC.EmailSentTypeID = 2 
			AND CAST( EmailSentDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, EmailSentDate) AS DATE)
			AND CAST(ISNULL(@EndDate, EmailSentDate) AS DATE)
			
		INSERT INTO #FinalResult(EmailToCandidateID,cnt)
		SELECT  EmailToCandidateID,COUNT(EmailToCandidateID) OVER() TotalCount
		FROM #TempResult
		ORDER BY EmailToCandidateID DESC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
		
		SELECT 
			FR.cnt as  TotalCount
			,ETC.EmailToCandidateID
			,ETC.EmailTo as Email
			,ETC.EmailSubject
			,EmailSentDate=CONVERT(VARCHAR(12),ETC.EmailSentDate,101)
			,RM.RequirementCode
			,UM.DisplayUserName
			,RM.RequirementID											
		FROM #FinalResult FR
			INNER JOIN  EmailToCandidate ETC WITH (NOLOCK) ON FR.EmailToCandidateID=ETC.EmailToCandidateID			
			INNER JOIN RequirementMaster RM WITH (NOLOCK)  ON ETC.RequirementID=RM.RequirementID 					
			LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=ETC.UserID
		UNION 
		SELECT 
			FR.cnt as  TotalCount
			,ETC.EmailToCandidateID
			,ETC.EmailTo as Email
			,ETC.EmailSubject
			,EmailSentDate=CONVERT(VARCHAR(12),ETC.EmailSentDate,101)
			,RM.RequirementCode
			,UM.DisplayUserName
			,RM.RequirementID			
		FROM #FinalResult  FR 
			INNER JOIN ArchiveDBData.Sourcepros.EmailToCandidate ETC WITH (NOLOCK) ON FR.EmailToCandidateID=ETC.EmailToCandidateID						
			INNER JOIN RequirementMaster RM WITH (NOLOCK) ON ETC.RequirementID=RM.RequirementID 					
			LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=ETC.UserID
			
		DROP TABLE #TempResult
		DROP TABLE #FinalResult

		DROP TABLE #UserByLocation
		DROP TABLE #TempClientAccountRequirmentForES

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

