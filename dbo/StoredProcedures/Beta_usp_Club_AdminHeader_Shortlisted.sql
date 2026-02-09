

CREATE PROCEDURE [Beta_usp_Club_AdminHeader_Shortlisted] 
/*
	Author		: Haresh
	Created On	: 03/08/2021
	Description	: AdminHeader Shortlisted details...............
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
			inner join UserPermission UM WITH(NOLOCK)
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
		IF @PageSize IS NULL
		BEGIN
			SET @PageSize = 10
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @PageSize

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

		-- get requirement ats by client account
		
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

			
			SELECT  MultipleSelectionID,RequirementID,UserID,ActionTaken,PositionsOpened,EmploymentProjectStatusMasterID,SubmissionStatus  
			INTO #TmpFinal FROM ( 
			SELECT Ms.MultipleSelectionID,SS.RequirementID,MSAction.UserID,MS.ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
				FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=SS.RequirementID
				WHERE Ms.ActionTaken = 4 AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate	
				 AND SS.CandidateID NOT IN
							 (
								 SELECT CandidateID
								 FROM CandidatePortal WITH (NOLOCK)
								 WHERE PortalNameID = 18
							 )				   
			)S



			SELECT 
				RM.RequirementID				
				,CMs.ClientName
				,ISNULL(cct.ClientContactName,'--') as ClientContactName
				,ISNULL(cct.ContactNumber,'') as ContactNumber
				,RM.RequirementCode
				,REQAD.BaseAddress as RequirementLocation				
				,JTM.JobTitleText
				
				,CM.CandidateID
				,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.EMAIL)AS CandidateName
				,CM.Email
				,CM.Home
				,CM.Mobile
				,CM.Fax
				,CM.Work
				,CM.WorkExt
				,Ad.BaseAddress	as CandidateLocation

				,am.ActionName as CurrentAction
				,convert(varchar(12),ms.ActionTakenDate,101)as ActionTakenDate
				,UM.DisplayUserName
				,COUNT(MS.MultipleSelectionID) OVER() TotalCount
			 from #TmpFinal cc 
				INNER JOIN MultipleSelection MS WITH (NOLOCK) on mS.MultipleSelectionID=cc.MultipleSelectionID
				INNER JOIN  Selection S WITH (NOLOCK) ON S.SelectionID=Ms.SelectionID
				INNER JOIN SingleSelection SS WITH (NOLOCK) on ss.SelectionID=S.SelectionID				
				INNER JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID
				
				LEFT JOIN MultipleSelection MSSub WITH (NOLOCK) ON MSSub.SelectionID=Ms.SelectionID AND MSSub.ActionTaken=3
				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID=CM.CandidateID
				INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID=RM.RequirementID	
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID=RM.RequirementID	
				LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID=RL.AddressID 

				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID=RM.ClientID
				LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID=RM.RequirementID
				LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID=rvm.ClientContactTxnID
				INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID=AM.ActionID
				LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID=RM.RequirementID				
				
				LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID=CM.CandidateID
				LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID=CCTX.AddressID 				
				
				INNER JOIN CategoryMaster Cat WITH(NOLOCK) ON Cat.CategoryID=RM.CategoryID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = cc.UserID
				LEFT JOIN RequirementUserTxn RT WITH(NOLOCK)
						ON RT.RequirementID=RM.RequirementID
					LEFT JOIN UserMaster AccountManager WITH(NOLOCK)
						ON AccountManager.UserID=RT.AccountManager
					LEFT JOIN UserMaster SDM WITH(NOLOCK)
						ON SDM.UserID=RT.SDMID
					LEFT JOIN UserMaster TeamLead WITH(NOLOCK)
						ON TeamLead.UserID=RT.TeamLead
				
			WHERE Ms.CompanyID=@CompanyID				
			AND (((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
					OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
					OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
					OR ((@RoleID=8)	AND  UM.UserID IN(SELECT UserID FROM @UserTemp) )
					OR (@RoleID=0 AND 1=1)
				)
			AND Cat.ClubID=ISNULL(@ClubID,Cat.ClubID)
			AND ((@IsClient=0 AND 1 = 1) 
				OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
				)--Nehal
				--Offset @firstRecord rows
				--Fetch Next @pageSize rows only option(Recompile);


		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

