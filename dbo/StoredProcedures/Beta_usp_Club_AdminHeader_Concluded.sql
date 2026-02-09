

CREATE PROCEDURE  [Beta_usp_Club_AdminHeader_Concluded] 
/*
Author		: Haresh
Created On	: 03/08/2021
Description	: AdminHeader Concluded details...............

Exec [Beta_usp_Club_AdminHeader_Concluded] 1,50,1,0,'01/01/2020','10/30/2020',0,1081,0,0,NULL,8,1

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
,@FilterBy INT=1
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
				SELECT Ms.MultipleSelectionID,S.RequirementID,MSAction.UserID,82 as ActionTaken,PositionsOpened=0,EPSD.EmploymentProjectStatusMasterID,SubmissionStatus=0
				FROM Selection S WITH (NOLOCK)
					INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
					INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID		
					INNER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=EOATXN.EmploymentOATXNID
					LEFT JOIN (			
									SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
										ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
										FROM EmploymentEnd  WITH(NOLOCK)
								) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND enddate.destrank = 1					
					INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID=EOATXN.EmploymentOATXNID
					INNER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				
				WHERE Ms.CompanyID = @CompanyID
					AND MS.ActionTaken=7		
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND RM.ClientID <> 110
				)S
	
		SELECT  ROW_NUMBER() OVER (ORDER BY Ss.SelectionID) AS RecordNo
				,RM.RequirementID				
				,CLI.ClientName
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
				,cat.CategoryName

				,ATM.ActionName as CurrentAction
				,CONVERT(VARCHAR(12),ms.ActionTakenDate,101)as ActionTakenDate
				,UM.DisplayUserName

				,hsm.HiringStatusText 
				,UMAM.DisplayUserName as AccountManager
				,UMSDM.DisplayUserName as ServiceDeliveryManager
				,UMBDM.DisplayUserName as BusinessDevelopmentManager
				
				,EPSD.ProjectStatusComment
				,ems.EmploymentProjectStatusText				
		FROM #tmpFinal cc 
			INNER JOIN MultipleSelection MS WITH(NOLOCK) 
				ON MS.MultipleSelectionID=cc.MultipleSelectionID AND MS.ActionTaken=7			
			INNER JOIN Selection SS WITH(NOLOCK)
				ON SS.SelectionID=MS.SelectionID
			INNER JOIN SingleSelection SLS WITH(NOLOCK)	
				ON SLS.SelectionID=SS.SelectionID
			INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
				ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
			INNER JOIN EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
				ON eoTxn.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID										
			INNER JOIN ActionMaster ATM WITH (NOLOCK) 
				ON SLS.ActionID = ATM.ActionID			
			INNER JOIN CandidateMaster CM WITH(NOLOCK)
				ON CM.CandidateID=SS.CandidateID
			LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)
				ON  CCTX.CandidateID=CM.CandidateID
			LEFT JOIN Beta_vw_AddressDetail Ad 
				ON Ad.AddressID=CCTX.AddressID 

			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=SS.RequirementID
			INNER JOIN JobTitleMaster JTM WITH (NOLOCK) 
				ON JTM.JobTitleID=RM.JobTitleID
			
			
			LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
				ON RL.RequirementID=RM.RequirementID	
			LEFT JOIN Beta_vw_AddressDetail REQAD 
				ON REQAD.AddressID=RL.AddressID
			
			INNER JOIN ClientMaster CLI WITH(NOLOCK)
				ON CLI.ClientID=RM.ClientID
			
			LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)
				ON RVM.RequirementID=RM.RequirementID
			LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)
				ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
			
			LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
				ON RUT.RequirementID=RM.RequirementID
			LEFT OUTER JOIN UserMaster UMAM WITH (NOLOCK)
				ON UMAM.UserID=RUT.AccountManager
			LEFT JOIN UserMaster UMSDM WITH (NOLOCK)on UMSDM.UserID=RUT.SDMID
			
			LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) 
				ON txnBDM.RequirementID=RM.RequirementID
			LEFT JOIN UserMaster UMBDM WITH (NOLOCK) ON UMBDM.UserID=txnBDM.BDMUserID

			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)	ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
			INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)	ON HSM.HiringStatusID=OAM.HiringStatusID

			LEFT JOIN MultipleSelection MSSub WITH (NOLOCK) ON MSSub.SelectionID=Ms.SelectionID AND MSSub.ActionTaken=3							
			INNER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
			LEFT OUTER JOIN (SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
									ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
									FROM EmploymentEnd  WITH(NOLOCK)
							) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
			INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
				ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
			LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) 
				ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
			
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
			

		WHERE eOTxn.CompanyID= @CompanyID 
		AND EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
		AND CAST( ISNULL(enddate.EEDate,E.ModifiedDate) AS DATE) 
			BETWEEN  CAST(@StartDate AS DATE)
			AND CAST(@EndDate AS DATE)	
		AND ( (@FilterBy=1 AND 1=1)
			OR (@FilterBy=2 and EPSD.EmploymentProjectStatusMasterID in(2,3,4,5,6,7))
			OR (@FilterBy=3 and EPSD.EmploymentProjectStatusMasterID in(8))
			OR (@FilterBy=4 and EPSD.EmploymentProjectStatusMasterID in(9))
			OR (@FilterBy=5 and EPSD.EmploymentProjectStatusMasterID in(12))
			)			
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
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

