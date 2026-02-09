


CREATE PROCEDURE [Beta_usp_Club_AdminHeader_CallStatus]
/*
Author		: Haresh
Created On	: 02/20/2020
Description	: AdminHeader CallStatus details...............

EXEC Beta_usp_Club_AdminHeader_CallStatus 1,20,1,1,'10/01/2021','10/30/2021',0,1081,0,0,NULL,8
*/
@PageNo INT = 1
,@PageSize INT = 10
,@CompanyID INT  = 0
,@Type INT = 0 -------- 1 = Year, 2 = Qtr, 3 = Month, 4 = Week, 5 = day, 0 = Custom Date range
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
			
		SELECT CandidateCallConversationTxnID,RequirementID,UserID,ActionTaken,PositionsOpened,EmploymentProjectStatusMasterID,SubmissionStatus  
		INTO #TmpFinal FROM ( 
					SELECT CandidateCallConversationTxnID, RM.RequirementID,CCCT.UserID,15 as ActionTaken, PositionsOpened=0 ,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
					FROM dbo.CandidateCallConversationTxn CCCT WITH (NOLOCK) 	
						INNER JOIN CallConversation Cc WITH (NOLOCK) ON cc.CallConversationID = CCCT.CallConversationID
						INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = CCCT.CandidateID
						INNER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = CCCT.RequirementID
					WHERE  CC.CompanyID = @CompanyID
						AND CandidateCallConversationDate BETWEEN @StartDate AND @EndDate
						AND  TemplateID NOT IN(12,19)
			)s
			
		SELECT COUNT(cct.CandidateCallConversationTxnID) OVER () TotalCount
			,RM.RequirementCode
			,ISNULL(NULLIF(CONCAT (cm.FirstName,' ',NULLIF(CONCAT (cm.LastName,' '), ' ')), ''), cm.EMAIL) AS CandidateName
			,CCT.ContactNumber
			,cct.RequirementID
			,cct.CandidateID
			,um.DisplayUserName
			,CandidateCallConversationDate=(convert(varchar(12),cct.CandidateCallConversationDate,101))
			,cc.CallSummary
		FROM #TmpFinal CAR WITH(NOLOCK) 	
		INNER JOIN dbo.CandidateCallConversationTxn CCT WITH (NOLOCK) ON cct.CandidateCallConversationTxnID=CAR.CandidateCallConversationTxnID
		INNER JOIN CallConversation Cc WITH (NOLOCK) ON cc.CallConversationID = cct.CallConversationID
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON cm.CandidateID = cct.CandidateID
		INNER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = CAR.RequirementID
		INNER JOIN CategoryMaster Cat WITH(NOLOCK) ON Cat.CategoryID=RM.CategoryID
		INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = CAR.UserID
		
		LEFT JOIN RequirementUserTxn RT WITH(NOLOCK)
					ON RT.RequirementID=RM.RequirementID
				LEFT JOIN UserMaster AccountManager WITH(NOLOCK)
					ON AccountManager.UserID=RT.AccountManager
				LEFT JOIN UserMaster SDM WITH(NOLOCK)
					ON SDM.UserID=RT.SDMID
				LEFT JOIN UserMaster TeamLead WITH(NOLOCK)
					ON TeamLead.UserID=RT.TeamLead
				
	
		WHERE (((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
					OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
					OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
					OR ((@RoleID=8)	AND  UM.UserID IN(SELECT UserID FROM @UserTemp) )
					OR (@RoleID=0 AND 1=1)
				)
			AND Cat.ClubID=ISNULL(@ClubID,Cat.ClubID)
			AND ((@IsClient=0 AND 1 = 1) 
				OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
				)--Nehal
			AND  TemplateID NOT IN(12,19)
			AND CC.CompanyID = @CompanyID
			AND CandidateCallConversationDate BETWEEN @StartDate AND @EndDate
						
		ORDER BY cct.CandidateCallConversationTxnID ASC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
				
		DROP TABLE #TmpFinal

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

