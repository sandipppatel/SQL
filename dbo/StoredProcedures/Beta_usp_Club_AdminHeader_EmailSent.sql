




CREATE PROCEDURE [dbo].[Beta_usp_Club_AdminHeader_EmailSent] 
/*
Author		: Haresh
Created On	: 03/08/2021
Description	: AdminHeader EmailSent details...............

EXEC Beta_usp_Club_AdminHeader_EmailSent  1,50,1,0,'01/01/2021','10/30/2021',0,1081,0,0,NULL,8

*/
@PageNo INT = 1
,@PageSize INT = 10
,@CompanyID INT  = 0
,@Type INT = 0 -------- 1 = day, 2 = week, 3 = Month, 4 = quarter, 5 = years , 0 = Custom Date range
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@ClientAccountTypeID INT=0
,@LogInUserID INT=0
,@ClubID INT=0
,@ClientIDs VARCHAR(2000)=NULL--Nehal
,@UserIDs VARCHAR(2000)=NULL
,@RoleID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		
		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110
		
		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			INNER JOIN UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID
		IF @ClubID=0
			BEGIN
				SET @ClubID=NULL
			END
		--Start Nehal
		IF @ClientIDs = '' OR @ClientIDs = '""'
			BEGIN
				SET @ClientIDs = null;
			END
		DECLARE @IsClient INT=0
        IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')
			BEGIN
				SET	@IsClient = 1;
			END
		--End
		IF @ClientAccountTypeID=0
			BEGIN
				SET @ClientAccountTypeID=NULL
			END
		IF @StartDate IS NULL
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			END

		IF @EndDate IS NULL
			BEGIN
				SET @EndDate = GETDATE()
			END;
		 	
		SET @StartDate = dateadd(d, datediff(d, 0, @StartDate), 0)						
		SET @EndDate=DATEADD(ms, 86399997,convert(varchar(12), @EndDate ,101))	
		
		IF OBJECT_ID('tempdb..#TmpFinal') IS NOT NULL
			DROP TABLE #TmpFinal

		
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
		
		IF @PageSize IS NULL
			BEGIN
				SET @PageSize = 10
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @PageSize
			
		SELECT EmailToCandidateTxnID,RequirementID,UserID,ActionTaken,PositionsOpened,EmploymentProjectStatusMasterID,SubmissionStatus  
		INTO #TmpFinal FROM ( 
				SELECT extx.EmailToCandidateTxnID,ETC.RequirementID,ETC.UserID,16 as ActionTaken, PositionsOpened=0 ,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
				FROM EmailToCandidate etc WITH (NOLOCK)
				INNER JOIN EmailToCandidateTxn extx WITH (NOLOCK) ON extx.EmailToCandidateID = etc.EmailToCandidateID
				LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=etc.RequirementID
				WHERE  etc.CompanyID = @CompanyID
					   AND etc.RequirementID>0
					   AND ETC.EmailSentDate BETWEEN @StartDate AND @EndDate
			)s	

		
		SELECT 
			ETC.EmailToCandidateID
			,ETC.EmailTo as Email
			,ETC.EmailSubject
			,EmailSentDate=CONVERT(VARCHAR(12),ETC.EmailSentDate,101)
			,RM.RequirementCode
			,UM.DisplayUserName
			,RM.RequirementID
			,COUNT(FR.EmailToCandidateTxnID) OVER() TotalCount											
		FROM #TmpFinal FR
			INNER JOIN EmailToCandidateTxn extx WITH (NOLOCK) ON extx.EmailToCandidateTxnID = FR.EmailToCandidateTxnID
			INNER JOIN  EmailToCandidate ETC WITH (NOLOCK) ON ETC.EmailToCandidateID=extx.EmailToCandidateID			
			INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=ETC.RequirementID 					
			
			LEFT JOIN UserMaster UM  WITH(NOLOCK) ON FR.UserID=UM.UserID
			LEFT JOIN RequirementUserTxn RT WITH(NOLOCK) ON RT.RequirementID=FR.RequirementID
			LEFT JOIN UserMaster AccountManager WITH(NOLOCK) ON AccountManager.UserID=RT.AccountManager
			LEFT JOIN UserMaster SDM WITH(NOLOCK) ON SDM.UserID=RT.SDMID
			LEFT JOIN UserMaster TeamLead WITH(NOLOCK) ON TeamLead.UserID=RT.TeamLead
			LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID
			WHERE 
				(((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
					OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
					OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
					OR ((@RoleID=8)	AND  UM.UserID IN(SELECT UserID FROM @UserTemp) )
				)	
				AND CM.ClubID=ISNULL(@ClubID,CM.ClubID)
				AND ((@IsClient=0 AND 1 = 1) 
					OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
					)--Nehal
		ORDER BY EmailToCandidateID DESC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

