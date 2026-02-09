CREATE PROCEDURE [Beta_Usp_AdminClub_Submission] 
/*
	Author		: Nehal
	Created On	: 01/18/2022
	Description	: AdminHeader Submission details...............
	Parameters	: Exec Usp_AdminClub_Submission 1, 2000, 3,'01/01/2022','01/31/2022',1,0, 1,1, 1078,0, '""','""',0,0 

*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int=0
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID INT  = 1
	,@ClientAccountTypeID INT=0
	,@SubmissionStatus INT=1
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
				SET @PageSize = 10
			END
		IF @ActionID=0 OR @ActionID IS NULL
			BEGIN
				SET @ActionID=2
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

		DECLARE @DateDiff INT = 0;
		SET @DateDiff = DATEDIFF(DAY, @StartDate, @EndDate)
		 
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

		CREATE Table #TempClientAccountRequirmentForP(RequirementID int)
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

		INSERT INTO #TempClientAccountRequirmentForP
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

		CREATE NONCLUSTERED INDEX [IX_#TempClientAccountRequirment_ForP]
				ON #TempClientAccountRequirmentForP ([RequirementID])	

		IF(@DateDiff < 32)
		BEGIN	
			SELECT 
				vwsm.RequirementID
				,vwsm.ClientName
				,ISNULL(cct.ClientContactName,'--') as ClientContactName
				,ISNULL(cct.ContactNumber,'') as ContactNumber
				,vwsm.RequirementCode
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
				,convert(varchar(12),vwsm.ActionTakenDate,101)as ActionTakenDate
				,UM.DisplayUserName as SubmittedBy				
				,SubmissionStatus=CASE WHEN vwsm.SubmissionStatus=1 THEN 'Pending' 
						WHEN vwsm.SubmissionStatus=2 THEN 'Submit' 
						ELSE 
							'Pending for review'
						END 
				,ResumeStatus=CASE WHEN ins.ResumeStatus=1 THEN 'Accept'
						WHEN ins.ResumeStatus = 2 THEN 'Hold Off'
						WHEN ins.ResumeStatus = 3 THEN 'Reject'
						WHEN ins.ResumeStatus = 4 THEN 'Pending Action'
						WHEN ins.ResumeStatus = 5 THEN 'Under Review'
						WHEN ins.ResumeStatus = 6 THEN 'Ready For Submit'
						WHEN ins.ResumeStatus = 7 THEN 'Submitted'
						ELSE
							'Pending Action'
						END 
				,COUNT(vwsm.MultipleSelectionID) OVER() TotalCount
			FROM [dbo].[VW_Submission] vwsm
				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON vwsm.CandidateID = CM.CandidateID
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = vwsm.RequirementID	
				LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID 

				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = vwsm.JobTitleID
				INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = vwsm.ClientID
				LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID = vwsm.RequirementID
				LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID=rvm.ClientContactTxnID
				INNER JOIN ActionMaster AM WITH (NOLOCK) ON vwsm.ActionID = AM.ActionID
				LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID = vwsm.RequirementID				
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = vwsm.ActionTakenByUserID	
				LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID = CM.CandidateID
				LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID = CCTX.AddressID
				LEFT JOIN(
					SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID 
						FROM IntensityDetailSelection WITH (NOLOCK) 
						GROUP BY SelectionID
					) AS Reviews ON Reviews.SelectionID = vwsm.SelectionID
				LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK) 
					ON ins.IntensityDetailID=Reviews.IntensityDetailID
				INNER JOIN #TempClientAccountRequirmentForP CAR WITH(NOLOCK) ON CAR.RequirementID = vwsm.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
			WHERE 
			--(
			--		(@ActionID=2 and @ActionID = 
			--		(SELECT ActionTaken
			--		 FROM [dbo].[VW_Prospective] vwp
			--		 WHERE vwp.ActionTakenDate BETWEEN  CAST(ISNULL(@StartDate, vwsm.ActionTakenDate) AS DATE)
			--				AND CAST(ISNULL(@EndDate, vwsm.ActionTakenDate) AS DATE)))
			--	--@ActionID=2 and vwsm.ActionTakenFor=@ActionID)
			--				OR
			--				(vwsm.SubmissionStatus = @SubmissionStatus))
					vwsm.SubmissionStatus = @SubmissionStatus
					AND vwsm.ActionTakenDate  
						BETWEEN  CAST(ISNULL(@StartDate, vwsm.ActionTakenDate) AS DATE)
							AND CAST(ISNULL(@EndDate, vwsm.ActionTakenDate) AS DATE)		 							
				order by vwsm.MultipleSelectionID asc

			--SELECT 
			--	RM.RequirementID				
			--	,CMs.ClientName
			--	,ISNULL(cct.ClientContactName,'--') as ClientContactName
			--	,ISNULL(cct.ContactNumber,'') as ContactNumber
			--	,RM.RequirementCode
			--	,REQAD.BaseAddress as RequirementLocation				
			--	,JTM.JobTitleText
				
			--	,CM.CandidateID
			--	,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.EMAIL)AS CandidateName
			--	,CM.Email
			--	,CM.Home
			--	,CM.Mobile
			--	,CM.Fax
			--	,CM.Work
			--	,CM.WorkExt
			--	,Ad.BaseAddress	as CandidateLocation

			--	,am.ActionName as CurrentAction
			--	,convert(varchar(12),ms.ActionTakenDate,101)as ActionTakenDate
			--	,UM.DisplayUserName as SubmittedBy				
			--	,SubmissionStatus=CASE WHEN sm.SubmissionStatus=1 THEN 'Pending' 
			--			WHEN sm.SubmissionStatus=2 THEN 'Submit' 
			--			ELSE 
			--				'Pending for review'
			--			END 
			--	,ResumeStatus=CASE WHEN ins.ResumeStatus=1 THEN 'Accept'
			--			WHEN ins.ResumeStatus = 2 THEN 'Hold Off'
			--			WHEN ins.ResumeStatus = 3 THEN 'Reject'
			--			WHEN ins.ResumeStatus = 4 THEN 'Pending Action'
			--			WHEN ins.ResumeStatus = 5 THEN 'Under Review'
			--			WHEN ins.ResumeStatus = 6 THEN 'Ready For Submit'
			--			WHEN ins.ResumeStatus = 7 THEN 'Submitted'
			--			ELSE
			--				'Pending Action'
			--			END 
			--	,COUNT(MS.MultipleSelectionID) OVER() TotalCount
			-- from MultipleSelection MS WITH (NOLOCK) 
			--	INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID=Ms.SelectionID
			--	INNER JOIN Selection S WITH (NOLOCK)ON S.SelectionID=Ms.SelectionID
			--	LEFT JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK)ON ST.MultipleSelectionID = MS.MultipleSelectionID
			--	LEFT JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID

			--	INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID=CM.CandidateID
			--	INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID=RM.RequirementID	
			--	LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID=RM.RequirementID	
			--	LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID=RL.AddressID 

			--	INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
			--	INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID=RM.ClientID
			--	LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID=RM.RequirementID
			--	LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID=rvm.ClientContactTxnID
			--	INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID=AM.ActionID
			--	LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID=RM.RequirementID				
			--	INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID	
			--	LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID=CM.CandidateID
			--	LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID=CCTX.AddressID 
			--	LEFT JOIN(
			--		SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID 
			--			FROM IntensityDetailSelection WITH (NOLOCK) 
			--			GROUP BY SelectionID
			--		) AS Reviews ON Reviews.SelectionID=S.SelectionID
			--	LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK) 
			--		ON ins.IntensityDetailID=Reviews.IntensityDetailID
			--	INNER JOIN #TempClientAccountRequirmentForP CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
			--	INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
			--	WHERE Ms.CompanyID=@CompanyID
			--		AND ((@ActionID=2 and MS.ActionTaken=@ActionID)
			--				OR(@ActionID=3 AND ms.ActionTaken=3 AND 
			--				 SM.SubmissionStatus = @SubmissionStatus))
			--		AND CAST( MS.ActionTakenDate AS DATE) 
			--			BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
			--				AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)		 							
			--	order by Ms.MultipleSelectionID asc
				----Offset @firstRecord rows
				----Fetch Next @pageSize rows only option(Recompile);
		END
		ELSE
			BEGIN
				SELECT 
				vwsm.RequirementID
				,vwsm.ClientName
				,ISNULL(cct.ClientContactName,'--') as ClientContactName
				,ISNULL(cct.ContactNumber,'') as ContactNumber
				,vwsm.RequirementCode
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
				,convert(varchar(12),vwsm.ActionTakenDate,101)as ActionTakenDate
				,UM.DisplayUserName as SubmittedBy				
				,SubmissionStatus=CASE WHEN vwsm.SubmissionStatus=1 THEN 'Pending' 
						WHEN vwsm.SubmissionStatus=2 THEN 'Submit' 
						ELSE 
							'Pending for review'
						END 
				,ResumeStatus=CASE WHEN ins.ResumeStatus=1 THEN 'Accept'
						WHEN ins.ResumeStatus = 2 THEN 'Hold Off'
						WHEN ins.ResumeStatus = 3 THEN 'Reject'
						WHEN ins.ResumeStatus = 4 THEN 'Pending Action'
						WHEN ins.ResumeStatus = 5 THEN 'Under Review'
						WHEN ins.ResumeStatus = 6 THEN 'Ready For Submit'
						WHEN ins.ResumeStatus = 7 THEN 'Submitted'
						ELSE
							'Pending Action'
						END 
				,COUNT(vwsm.MultipleSelectionID) OVER() TotalCount
			FROM [dbo].[VW_Submission] vwsm
				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON vwsm.CandidateID = CM.CandidateID
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = vwsm.RequirementID	
				LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID 

				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = vwsm.JobTitleID
				INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = vwsm.ClientID
				LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID = vwsm.RequirementID
				LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID=rvm.ClientContactTxnID
				INNER JOIN ActionMaster AM WITH (NOLOCK) ON vwsm.ActionID = AM.ActionID
				LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID = vwsm.RequirementID				
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = vwsm.ActionTakenByUserID	
				LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID = CM.CandidateID
				LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID = CCTX.AddressID
				LEFT JOIN(
					SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID 
						FROM IntensityDetailSelection WITH (NOLOCK) 
						GROUP BY SelectionID
					) AS Reviews ON Reviews.SelectionID = vwsm.SelectionID
				LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK) 
					ON ins.IntensityDetailID=Reviews.IntensityDetailID
				INNER JOIN #TempClientAccountRequirmentForP CAR WITH(NOLOCK) ON CAR.RequirementID = vwsm.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
			WHERE 
			--(
			--	--(@ActionID=2 and vwsm.ActionTakenFor=@ActionID)
			--	--			OR(vwsm.SubmissionStatus = @SubmissionStatus
			--	(@ActionID=2 and @ActionID = 
			--		(SELECT ActionTaken
			--		 FROM [dbo].[VW_Prospective] vwp
			--		 WHERE vwp.ActionTakenDate BETWEEN  CAST(ISNULL(@StartDate, vwsm.ActionTakenDate) AS DATE)
			--				AND CAST(ISNULL(@EndDate, vwsm.ActionTakenDate) AS DATE)))
			--				OR(vwsm.SubmissionStatus = @SubmissionStatus))
				vwsm.SubmissionStatus = @SubmissionStatus
					AND vwsm.ActionTakenDate  
						BETWEEN  CAST(ISNULL(@StartDate, vwsm.ActionTakenDate) AS DATE)
							AND CAST(ISNULL(@EndDate, vwsm.ActionTakenDate) AS DATE)		 							
				order by vwsm.MultipleSelectionID asc

			--SELECT 
			--	RM.RequirementID				
			--	,CMs.ClientName
			--	,ISNULL(cct.ClientContactName,'--') as ClientContactName
			--	,ISNULL(cct.ContactNumber,'') as ContactNumber
			--	,RM.RequirementCode
			--	,REQAD.BaseAddress as RequirementLocation				
			--	,JTM.JobTitleText
				
			--	,CM.CandidateID
			--	,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.EMAIL)AS CandidateName
			--	,CM.Email
			--	,CM.Home
			--	,CM.Mobile
			--	,CM.Fax
			--	,CM.Work
			--	,CM.WorkExt
			--	,Ad.BaseAddress	as CandidateLocation

			--	,am.ActionName as CurrentAction
			--	,convert(varchar(12),ms.ActionTakenDate,101)as ActionTakenDate
			--	,UM.DisplayUserName as SubmittedBy				
			--	,SubmissionStatus=CASE WHEN sm.SubmissionStatus=1 THEN 'Pending' 
			--			WHEN sm.SubmissionStatus=2 THEN 'Submit' 
			--			ELSE 
			--				'Pending for review'
			--			END 
			--	,ResumeStatus=CASE WHEN ins.ResumeStatus=1 THEN 'Accept'
			--			WHEN ins.ResumeStatus = 2 THEN 'Hold Off'
			--			WHEN ins.ResumeStatus = 3 THEN 'Reject'
			--			WHEN ins.ResumeStatus = 4 THEN 'Pending Action'
			--			WHEN ins.ResumeStatus = 5 THEN 'Under Review'
			--			WHEN ins.ResumeStatus = 6 THEN 'Ready For Submit'
			--			WHEN ins.ResumeStatus = 7 THEN 'Submitted'
			--			ELSE
			--				'Pending Action'
			--			END 
			--	,COUNT(MS.MultipleSelectionID) OVER() TotalCount
			-- from MultipleSelection MS WITH (NOLOCK) 
			--	INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID=Ms.SelectionID
			--	INNER JOIN Selection S WITH (NOLOCK)ON S.SelectionID=Ms.SelectionID
			--	LEFT JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK)ON ST.MultipleSelectionID = MS.MultipleSelectionID
			--	LEFT JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID

			--	INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID=CM.CandidateID
			--	INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID=RM.RequirementID	
			--	LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID=RM.RequirementID	
			--	LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID=RL.AddressID 

			--	INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
			--	INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID=RM.ClientID
			--	LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID=RM.RequirementID
			--	LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID=rvm.ClientContactTxnID
			--	INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID=AM.ActionID
			--	LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID=RM.RequirementID				
			--	INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID	
			--	LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID=CM.CandidateID
			--	LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID=CCTX.AddressID 
			--	LEFT JOIN(
			--		SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID 
			--			FROM IntensityDetailSelection WITH (NOLOCK) 
			--			GROUP BY SelectionID
			--		) AS Reviews ON Reviews.SelectionID=S.SelectionID
			--	LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK) 
			--		ON ins.IntensityDetailID=Reviews.IntensityDetailID
			--	INNER JOIN #TempClientAccountRequirmentForP CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
			--	INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
			--	WHERE Ms.CompanyID=@CompanyID
			--		AND ((@ActionID=2 and MS.ActionTaken=@ActionID)
			--				OR(@ActionID=3 AND ms.ActionTaken=3 AND 
			--				 SM.SubmissionStatus = @SubmissionStatus))
			--		AND CAST( MS.ActionTakenDate AS DATE) 
			--			BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
			--				AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)			 							
			--	order by Ms.MultipleSelectionID asc
				Offset @firstRecord rows
				Fetch Next @pageSize rows only option(Recompile);
			END



		DROP TABLE #UserByLocation
		DROP TABLE #TempClientAccountRequirmentForP
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

