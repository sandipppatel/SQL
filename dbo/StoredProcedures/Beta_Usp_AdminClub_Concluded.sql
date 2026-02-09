CREATE PROCEDURE  [Beta_Usp_AdminClub_Concluded] 
/*
Author		: Nehal
Created On	: 01/20/2022
Description	: AdminHeader Concluded details...............
*/
@PageNo INT = 1
,@PageSize INT = 10
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@FilterBy INT=1
,@LocationID INT  = 1 
,@ClientAccountTypeID INT=0
,@CompanyID INT=0
,@LogInUserID INT=0
--Admin/Club parameter
,@ClubID INT=0
,@ClientIDs VARCHAR(2000)=NULL
,@UserIDs VARCHAR(2000)=NULL
,@RoleID INT=0
,@MspMasterID INT=0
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
				SET @PageSize = 10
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

		IF @MspMasterID=0
			BEGIN
				SET @MspMasterID=NULL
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

		CREATE Table #TempClientAccountRequirment_ForC(
				RequirementID int, 
				AccountManager int, 
				SDMID int
				)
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

		INSERT INTO #TempClientAccountRequirment_ForC
				SELECT distinct rm.RequirementID
					,RT.AccountManager
					,RT.SDMID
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

		CREATE NONCLUSTERED INDEX [IX_#TempClientAccountRequirment_ForC]
				ON #TempClientAccountRequirment_ForC ([RequirementID])
		
		SELECT 
			 ROW_NUMBER() OVER (ORDER BY vwc.SelectionID) AS RecordNo
			,vwc.RequirementID
			,CLM.ClientName
			,ISNULL(CCT.ClientContactName,'--') as ClientContactName
			,ISNULL(CCT.ContactNumber,'') as ContactNumber
			,vwc.RequirementCode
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

			,ATM.ActionName as CurrentAction
			,UMsub.DisplayUserName
			,vwc.HiringStatusText
			,UMAM.DisplayUserName as AccountManager
			,UMSDM.DisplayUserName as ServiceDeliveryManager
			,UMBDM.DisplayUserName as BusinessDevelopmentManager

			,CONVERT(VARCHAR(12),vwc.ActionTakenDate,101)as ActionTakenDate
			,vwc.EmploymentProjectStatusText
			,vwc.ProjectStatusComment

		FROM [dbo].[VW_Concluded] vwc
			INNER JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = vwc.ClientID
			LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = vwc.RequirementID
			LEFT JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
			LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = vwc.RequirementID	
			LEFT JOIN Beta_vw_AddressDetail REQAD ON REQAD.AddressID = RL.AddressID
			INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = vwc.JobTitleID
			INNER JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID = vwc.CandidateID
			LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON  CCTX.CandidateID = CM.CandidateID
			LEFT JOIN Beta_vw_AddressDetail Ad ON Ad.AddressID = CCTX.AddressID
			INNER JOIN ActionMaster ATM WITH (NOLOCK) ON vwc.ForCurrentAction = ATM.ActionID
			LEFT JOIN UserMaster UMsub WITH (NOLOCK) ON UMsub.UserID = vwc.SubmissionByUserID
			INNER JOIN #TempClientAccountRequirment_ForC TCAR ON TCAR.RequirementID = vwc.RequirementID
			LEFT JOIN UserMaster UMAM WITH (NOLOCK) ON UMAM.UserID = TCAR.AccountManager
			LEFT JOIN UserMaster UMSDM WITH (NOLOCK) ON UMSDM.UserID = TCAR.SDMID
			LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) ON txnBDM.RequirementID = vwc.RequirementID
			LEFT JOIN UserMaster UMBDM WITH (NOLOCK) ON UMBDM.UserID = txnBDM.BDMUserID
		WHERE 
			vwc.EmploymentProjectStatusMasterID NOT IN (1,10,11)
		AND (vwc.ActionTakenDate BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))	
		AND ( (@FilterBy=1 AND 1=1)
			OR (@FilterBy=2 and vwc.EmploymentProjectStatusMasterID in(2,3,4,5,6,7))
			OR (@FilterBy=3 and vwc.EmploymentProjectStatusMasterID in(8))
			OR (@FilterBy=4 and vwc.EmploymentProjectStatusMasterID in(9))
			OR (@FilterBy=5 and vwc.EmploymentProjectStatusMasterID in(12))
			OR (@FilterBy=6 and vwc.EmploymentProjectStatusMasterID in(6))
			)

		DROP TABLE #UserByLocation
		DROP TABLE #TempClientAccountRequirment_ForC
		--SELECT  ROW_NUMBER() OVER (ORDER BY Ss.SelectionID) AS RecordNo
		--		,RM.RequirementID				
		--		,CLI.ClientName
		--		,ISNULL(cct.ClientContactName,'--') as ClientContactName
		--		,ISNULL(cct.ContactNumber,'') as ContactNumber
		--		,RM.RequirementCode
		--		,REQAD.BaseAddress as RequirementLocation				
		--		,JTM.JobTitleText
				
		--		,CM.CandidateID
		--		,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.EMAIL)AS CandidateName
		--		,CM.Email
		--		,CM.Home
		--		,CM.Mobile
		--		,CM.Fax
		--		,CM.Work
		--		,CM.WorkExt
		--		,Ad.BaseAddress	as CandidateLocation
		--		,cat.CategoryName

		--		,ATM.ActionName as CurrentAction
		--		,CONVERT(VARCHAR(12),ISNULL(enddate.EEDate,E.ModifiedDate),101)as ActionTakenDate
		--		,UMsub.DisplayUserName

		--		,hsm.HiringStatusText 
		--		,UMAM.DisplayUserName as AccountManager
		--		,UMSDM.DisplayUserName as ServiceDeliveryManager
		--		,UMBDM.DisplayUserName as BusinessDevelopmentManager
				
		--		,EPSD.ProjectStatusComment
		--		,ems.EmploymentProjectStatusText				
		--FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
		--	INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
		--		ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
		--	INNER JOIN MultipleSelection MS WITH(NOLOCK) 
		--		ON MS.MultipleSelectionID=oTxn.MultipleSelectionID AND MS.ActionTaken=7
		--	INNER JOIN Selection SS WITH(NOLOCK)
		--		ON SS.SelectionID=MS.SelectionID
		--	INNER JOIN SingleSelection SLS WITH(NOLOCK)	
		--		ON SLS.SelectionID=SS.SelectionID
		--	INNER JOIN ActionMaster ATM WITH (NOLOCK) 
		--		ON SLS.ActionID = ATM.ActionID
			
		--	INNER JOIN CandidateMaster CM WITH(NOLOCK)
		--		ON CM.CandidateID=SS.CandidateID
		--	LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)
		--		ON  CCTX.CandidateID=CM.CandidateID
		--	LEFT JOIN Beta_vw_AddressDetail Ad 
		--		ON Ad.AddressID=CCTX.AddressID 

		--	INNER JOIN RequirementMaster RM WITH(NOLOCK)
		--		ON RM.RequirementID=SS.RequirementID
		--	INNER JOIN JobTitleMaster JTM WITH (NOLOCK) 
		--		ON JTM.JobTitleID=RM.JobTitleID
		--	LEFT JOIN  CategoryMaster cat WITH (NOLOCK) 
		--		ON cat.CategoryID=RM.CategoryID
			
		--	LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
		--		ON RL.RequirementID=RM.RequirementID	
		--	LEFT JOIN Beta_vw_AddressDetail REQAD 
		--		ON REQAD.AddressID=RL.AddressID
			
		--	INNER JOIN ClientMaster CLI WITH(NOLOCK)
		--		ON CLI.ClientID=RM.ClientID
			
		--	LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)
		--		ON RVM.RequirementID=RM.RequirementID
		--	LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)
		--		ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
			
		--	LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
		--		ON RUT.RequirementID=RM.RequirementID
		--	LEFT OUTER JOIN UserMaster UMAM WITH (NOLOCK)
		--		ON UMAM.UserID=RUT.AccountManager
		--	LEFT JOIN UserMaster UMSDM WITH (NOLOCK)on UMSDM.UserID=RUT.SDMID
			
		--	LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) 
		--		ON txnBDM.RequirementID=RM.RequirementID
		--	LEFT JOIN UserMaster UMBDM WITH (NOLOCK)
		--		ON UMBDM.UserID=txnBDM.BDMUserID

				

		--	INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)		
		--		ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
		--	INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)	
		--		ON HSM.HiringStatusID=OAM.HiringStatusID

		--	LEFT JOIN MultipleSelection MSSub WITH (NOLOCK) ON MSSub.SelectionID=Ms.SelectionID AND MSSub.ActionTaken=3			
		--		LEFT JOIN UserMaster UMsub WITH (NOLOCK) ON UMsub.UserID=MSSub.UserID	

		--	INNER JOIN Employment E WITH(NOLOCK)
		--		ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
		--	LEFT OUTER JOIN (SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
		--							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
		--							FROM EmploymentEnd  WITH(NOLOCK)
		--					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
		--	INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
		--		ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
		--	LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) 
		--		ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
		--WHERE eOTxn.CompanyID= @CompanyID 
		--AND EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
		--AND CAST( ISNULL(enddate.EEDate,E.ModifiedDate) AS DATE) 
		--	BETWEEN  CAST(@StartDate AS DATE)
		--	AND CAST(@EndDate AS DATE)	
		--AND CLI.ClientID <> 110
		--AND ( (@FilterBy=1 AND 1=1)
		--	OR (@FilterBy=2 and epsd.EmploymentProjectStatusMasterID in(2,3,4,5,6,7))
		--	OR (@FilterBy=3 and epsd.EmploymentProjectStatusMasterID in(8))
		--	OR (@FilterBy=4 and epsd.EmploymentProjectStatusMasterID in(9))
		--	OR (@FilterBy=5 and epsd.EmploymentProjectStatusMasterID in(12))
		--	OR (@FilterBy=6 and epsd.EmploymentProjectStatusMasterID in(6))
		--	)
		--AND ((@Inhouse>0 AND 1=1)
		--						OR( @Inhouse=0 AND 
		--						(RM.ClientID<>@InHouseClientID
		--						OR (RM.RequirementID IN (
		--						(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
		--								union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
		--								union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
		--						))))	
				
			--Order by (Select NULL)
			--OFFSET @FIRSTRECORD ROWS
			--FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

