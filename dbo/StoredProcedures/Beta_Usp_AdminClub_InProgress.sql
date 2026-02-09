
CREATE PROCEDURE [Beta_Usp_AdminClub_InProgress]
/*
Author		: Nehal
Created On	: 01/17/2022
Description	: AdminHeader InProgress (Employement On Borading Status) details...............
			  This will handle tile details of Offer Accepted, On Boarding, Hired and Negative Start in Admin 
EXEC Usp_AdminClub_InProgress 1, 2000, '2022-01-28', '2022-01-29', 1, 0, 3, 1, 1078, 1, 1, '""', '""', 0, 0 
*/

@PageNo INT = 1
	,@PageSize INT = 10
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID INT = 1
	,@ClientAccountTypeID INT=0
	,@HiringStatusID INT=1
	,@CompanyID INT=0
	,@LogInUserID INT=0
	,@IsOnBoarding INT = 0
	--Admin/Club parameter
	,@ClubID INT=0
	,@ClientIDs VARCHAR(2000) = NULL
	,@UserIDs VARCHAR(2000) = NULL
	,@RoleID INT = 0
	,@MSPMasterID INT=0
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110
		
		DECLARE @IsOnBoardingBit bit=0
		If(@IsOnBoarding=1)
			SET @IsOnBoardingBit =1

		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID
		SET @EndDate=DATEADD(ms, 86399997,@EndDate)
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
			END
		ELSE
			BEGIN
				SET @EndDate = DATEADD(DD, 1, @EndDate);
			END;;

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

		CREATE Table #TempClientAccountRequirmentForInPrg(
		RequirementID int, 
		RequirementCode varchar(max), 
		CategoryName varchar(max), 
		ClientName varchar(max), 
		JobTitleID int,
		AccountManager int, 
		SDMID int)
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

		INSERT INTO #TempClientAccountRequirmentForInPrg
				SELECT distinct RM.RequirementID as RequirementID
					, RM.RequirementCode as RequirementCode
					, CM.CategoryName as CategoryName
					, CLIENT.ClientName as ClientName
					, RM.JobTitleID as JobTitleID
					, RT.AccountManager as AccountManager
					, RT.SDMID as SDMID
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

		CREATE NONCLUSTERED INDEX [IX_#TempClientAccountRequirment_ForInPrg]
				ON #TempClientAccountRequirmentForInPrg ([RequirementID])	


--select * from #TempClientAccountRequirmentForInPrg;

		----------Select * from HiringStatusMaster
		-----------   On Boarding Candidate Marge to Hired Candidate.On Boarding Status = 1

		SELECT 
			ROW_NUMBER() OVER (ORDER BY vwoa.SelectionID) AS RecordNo
				,CAR.RequirementID				
				,CAR.ClientName
				,ISNULL(cct.ClientContactName,'--') as ClientContactName
				,ISNULL(cct.ContactNumber,'') as ContactNumber
				,CAR.RequirementCode
				,REQAD.BaseAddress as RequirementLocation				
				,JTM.JobTitleText
				
				,CM.CandidateID
				,ISNULL(FirstName,'') as FirstName
				,ISNULL(LastName,'') as LastName
				,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.EMAIL)AS CandidateName
				,CM.Email
				,CM.Home
				,CM.Mobile
				,CM.Fax
				,CM.Work
				,CM.WorkExt
				,Ad.BaseAddress	as CandidateLocation
				,CAR.CategoryName

				,AM.ActionName as CurrentAction
				,CONVERT(VARCHAR(12), vwoa.ActionTakenDate,101)as ActionTakenDate
				,UMsub.DisplayUserName

				,hsm.HiringStatusText 
				,UMAM.DisplayUserName as 'AccountManager'
				,UMSDM.DisplayUserName as ServiceDeliveryManager
				,UMBDM.DisplayUserName as BDM
				,pnm.PortalNameText
				,@HiringStatusID as HiringStatusID
				--,nullif(RFNHM.ReasonForNotHiredText,'')+ ' : '+ 
				,CASE WHEN (RFNHM.ReasonForNotHiredText IS NULL OR RFNHM.ReasonForNotHiredText = '')
					THEN vwoa.Comment 
					ELSE RFNHM.ReasonForNotHiredText +' : ' + vwoa.Comment 
				END AS Comments
				--,vwoa.Comment as Comment
				,vwoa.ReasonForNotHiredID
				,vwoa.OfferAcceptedStartDate
				,vwoa.OfferAcceptedEndDate
				,vwoa.OfferAcceptedID
				,vwoa.OfferAcceptedTXNID
				--,Cl.ClientAccountTypeID
				,count(1) over() AS TotalCount
				,OfferReceivedStartDate  = vwoa.CreatedDate

				,OBSTxn.OnBoardingStatusID
				,OnBoardingStatusDate=OBSTxn.ModifiedDate
				--,CL.BackGroundCheckUrl
				--,CL.DrugTestCheckUrl 
				,OBET.UserID
				,OBETUM.DisplayUserName as OnBoardingExecutive
				,OBETST.OnBoardingStatusText
				,vwoa.PayRateToCandidate
				,vwoa.BillRateFromClient
			,CASE WHEN OBSTxn.OnBoardingStatusID =2 THEN 
					(((DATEDIFF(dd, vwoa.CreatedDate, GETDATE()) + 0)
					  -(DATEDIFF(wk, vwoa.CreatedDate, GETDATE()) * 2)
					  -(CASE WHEN DATENAME(dw, vwoa.CreatedDate) = 'Sunday' THEN 1 ELSE 0 END)
					  -(CASE WHEN DATENAME(dw, GETDATE()) = 'Saturday' THEN 1 ELSE 0 END))
					  - ISNULL(OnHoldTotalDay,0))
				WHEN OBSTxn.ModifiedDate IS NOT NULL THEN	
					(((DATEDIFF(dd, vwoa.CreatedDate, OBSTxn.ModifiedDate) + 0)
					  -(DATEDIFF(wk, vwoa.CreatedDate, OBSTxn.ModifiedDate) * 2)
					  -(CASE WHEN DATENAME(dw, vwoa.CreatedDate) = 'Sunday' THEN 1 ELSE 0 END)
					  -(CASE WHEN DATENAME(dw, OBSTxn.ModifiedDate) = 'Saturday' THEN 1 ELSE 0 END))
					  - ISNULL(OnHoldTotalDay,0))
			  END AS DayToClear	,
			  vwoa.JobTypeID

		FROM [dbo].[VW_OfferAccepted] vwoa
			INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = vwoa.HiringStatusID
			INNER JOIN ActionMaster AM WITH (NOLOCK) on vwoa.ActionID = AM.ActionID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) on vwoa.CandidateID = CM.CandidateID

			INNER JOIN #TempClientAccountRequirmentForInPrg CAR WITH(NOLOCK) ON CAR.RequirementID = vwoa.RequirementID
			
			LEFT JOIN  UserMaster UMAM WITH (NOLOCK) on UMAM.UserID = CAR.AccountManager
			LEFT JOIN UserMaster UMSDM WITH (NOLOCK)on UMSDM.UserID = CAR.SDMID
			
			LEFT JOIN  CandidatePortal cp WITH (NOLOCK) on cp.CandidateID = CM.CandidateID
			LEFT JOIN  PortalNameMaster pnm WITH (NOLOCK) on pnm.PortalNameID = Cp.PortalNameID
			LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID = CM.CandidateID
			LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID = CCTX.AddressID

			INNER JOIN JobTitleMaster JTM WITH (NOLOCK) on JTM.JobTitleID = CAR.JobTitleID
			LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) on Rvm.RequirementID = CAR.RequirementID
			LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) on cct.ClientContactTxnID = rvm.ClientContactTxnID
			LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = CAR.RequirementID	
			LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID

			LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) on txnBDM.RequirementID = CAR.RequirementID
			LEFT JOIN UserMaster UMBDM WITH (NOLOCK)on UMBDM.UserID=txnBDM.BDMUserID

			LEFT JOIN UserMaster UMsub WITH (NOLOCK) ON UMsub.UserID = vwoa.SubmissionByUserID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = UMsub.UserID

			LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = vwoa.OfferAcceptedTXNID
			LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
			LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
			LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
			LEFT JOIN ReasonForNotHiredMaster RFNHM WITH (NOLOCK) on  RFNHM.ReasonForNotHiredID = vwoa.ReasonForNotHiredID

			LEFT JOIN(
			SELECT OfferAcceptedID,ISNULL(ModifiedDate, CreatedDate) AS ModifiedDate, OnBoardingStatusID,
				ROW_NUMBER() OVER(PARTITION BY OfferAcceptedID ORDER BY ISNULL(ModifiedDate, CreatedDate) DESC)destrank
				FROM OnBoardingStatusTxn WITH(NOLOCK)
			)OBSTxn ON OBSTxn.OfferAcceptedID = vwoa.OfferAcceptedID AND OBSTxn.destrank = 1
			--query for subtract onhold days
			LEFT JOIN
			(			
				SELECT OnHoldTotalDay=ISNULL(SUM(OnHoldDays.OnHoldDayCnt),0)
					,OnHoldDays.OfferAcceptedID
				FROM ( SELECT 
						OfferAcceptedID
						,CreatedDate=CONVERT(VARCHAR, CreatedDate, 110) 
						,ModifiedDate=CONVERT(VARCHAR, ModifiedDate, 110)
						,OnHoldDayCnt=((DATEDIFF(dd, CONVERT(VARCHAR, CreatedDate, 110), CONVERT(VARCHAR, ModifiedDate, 110)) + 1)
							  -(DATEDIFF(wk, CONVERT(VARCHAR, CreatedDate, 110), CONVERT(VARCHAR, ModifiedDate, 110)) * 2)
							  -(CASE WHEN DATENAME(dw, CONVERT(VARCHAR, CreatedDate, 110)) = 'Sunday' THEN 1 ELSE 0 END)
							  -(CASE WHEN DATENAME(dw, CONVERT(VARCHAR, ModifiedDate, 110)) = 'Saturday' THEN 1 ELSE 0 END))
					FROM OnBoardingStatusTxn aa
					WHERE aa.OnBoardingStatusID=4
					GROUP BY OfferAcceptedID
						,CONVERT(VARCHAR, CreatedDate, 110)
						,CONVERT(VARCHAR, ModifiedDate, 110)
					) OnHoldDays 
				GROUP BY OnHoldDays.OfferAcceptedID
			)OnHold ON OnHold.OfferAcceptedID = vwoa.OfferAcceptedID

			--end of onhold days subtract from dayto clear

			LEFT JOIN  OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON  OBET.OfferAcceptedID = vwoa.OfferAcceptedID
			LEFT JOIN  UserMaster OBETUM WITH(NOLOCK) ON  OBET.UserID = OBETUM.UserID
			LEFT JOIN  OnBoardingStatusMaster OBETST WITH(NOLOCK) ON  OBETST.OnBoardingStatusID = OBSTxn.OnBoardingStatusID
			LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON vwoa.JobTypeID = JT.JobTypeID

		WHERE (@HiringStatusID =1 AND  vwoa.HiringStatusID = 1  
						AND ((@IsOnBoardingBit = 0 AND vwoa.CreatedDate BETWEEN @StartDate AND @EndDate)
							OR (@IsOnBoardingBit = 1))
											
						
						)
					
				OR( @HiringStatusID =2 AND  vwoa.HiringStatusID = 2  
						AND isnull(E.EmploymentStartDate, vwoa.OfferAcceptedStartDate) 
						BETWEEN CAST(ISNULL(@StartDate, isnull(E.EmploymentStartDate, vwoa.OfferAcceptedStartDate)) AS DATE)
						AND CAST(ISNULL(@EndDate, isnull(E.EmploymentStartDate, vwoa.OfferAcceptedStartDate)) AS DATE))	
				
				OR(@HiringStatusID =3 AND  vwoa.HiringStatusID = 3 
						AND isnull(vwoa.ModifiedDate, vwoa.CreatedDate)  
						BETWEEN  CAST(ISNULL(@StartDate, isnull(vwoa.ModifiedDate, vwoa.CreatedDate)) AS DATE)
						AND CAST(ISNULL(@EndDate, isnull(vwoa.ModifiedDate, vwoa.CreatedDate)) AS DATE))	

		--SELECT   ROW_NUMBER() OVER (ORDER BY S.SelectionID) AS RecordNo
		--		,CAR.RequirementID				
		--		,CAR.ClientName
		--		,ISNULL(cct.ClientContactName,'--') as ClientContactName
		--		,ISNULL(cct.ContactNumber,'') as ContactNumber
		--		,CAR.RequirementCode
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
		--		,CAR.CategoryName

		--		,AM.ActionName as CurrentAction
		--		,CONVERT(VARCHAR(12),ms.ActionTakenDate,101)as ActionTakenDate
		--		,UMsub.DisplayUserName

		--		,hsm.HiringStatusText 
		--		,UMAM.DisplayUserName as AccountManager
		--		,UMSDM.DisplayUserName as ServiceDeliveryManager
		--		,UMBDM.DisplayUserName as BusinessDevelopmentManager
		--		,pnm.PortalNameText
		--		,@HiringStatusID as HiringStatusID
		--		,nullif(RFNHM.ReasonForNotHiredText,'')+ ' : '+ OAM.Comment AS  Comments
		--		,Oam.ReasonForNotHiredID
		--	 from MultipleSelection MS WITH (NOLOCK) 
		--		INNER JOIN SingleSelection SS WITH (NOLOCK) on ss.SelectionID=Ms.SelectionID
		--		INNER JOIN Selection S WITH (NOLOCK)		on S.SelectionID=Ms.SelectionID
		--		INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) 	ON OAT.MultipleSelectionID = MS.MultipleSelectionID
		--		INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
		--		INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID= OAM.HiringStatusID
		--		INNER JOIN ActionMaster AM WITH (NOLOCK) on SS.ActionID=AM.ActionID

		--		INNER JOIN CandidateMaster CM WITH (NOLOCK) on S.CandidateID=CM.CandidateID
		--		LEFT JOIN  CandidatePortal cp WITH (NOLOCK) on cp.CandidateID=CM.CandidateID
		--		LEFT JOIN  PortalNameMaster pnm WITH (NOLOCK) on pnm.PortalNameID=Cp.PortalNameID
		--		LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID=CM.CandidateID
		--		LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID=CCTX.AddressID
				
		--		INNER JOIN #TempClientAccountRequirmentForHrd CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				

		--		--INNER JOIN RequirementMaster RM WITH (NOLOCK) on S.RequirementID=RM.RequirementID	
		--		--LEFT JOIN  CategoryMaster cat WITH (NOLOCK) on cat.CategoryID=RM.CategoryID
				
		--		--INNER JOIN ClientMaster CMs WITH (NOLOCK) on cms.ClientID=RM.ClientID

		--		--LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) on RUT.RequirementID=RM.RequirementID
		--		LEFT JOIN  UserMaster UMAM WITH (NOLOCK) on UMAM.UserID=CAR.AccountManager
		--		LEFT JOIN UserMaster UMSDM WITH (NOLOCK)on UMSDM.UserID=CAR.SDMID

		--		INNER JOIN JobTitleMaster JTM WITH (NOLOCK) on JTM.JobTitleID=CAR.JobTitleID
		--		LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) on Rvm.RequirementID=CAR.RequirementID
		--		LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) on cct.ClientContactTxnID=rvm.ClientContactTxnID
		--		LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID=CAR.RequirementID	
		--		LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID=RL.AddressID
				
				

		--		LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) on txnBDM.RequirementID=CAR.RequirementID
		--		LEFT JOIN UserMaster UMBDM WITH (NOLOCK)on UMBDM.UserID=txnBDM.BDMUserID

		--		LEFT JOIN MultipleSelection MSSub WITH (NOLOCK) ON MSSub.SelectionID=Ms.SelectionID AND MSSub.ActionTaken=3			
		--		LEFT JOIN UserMaster UMsub WITH (NOLOCK) ON UMsub.UserID=MSSub.UserID	
		--		INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UMsub.UserID

		--		LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
		--		LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
		--		LEFT OUTER JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
		--		LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
		--		Left join ReasonForNotHiredMaster RFNHM WITH (NOLOCK) on  RFNHM.ReasonForNotHiredID=OAM.ReasonForNotHiredID
		--	WHERE Ms.CompanyID=@CompanyID 
		--		AND SS.ActionID = 7
		--		AND Ms.ActionTaken = 7
		--		AND ((@HiringStatusID =1 
		--			AND  OAM.HiringStatusID = 1  
		--			AND OAM.CreatedDate BETWEEN  @StartDate AND @EndDate)
					
		--		OR( @HiringStatusID =2 
		--			AND  OAM.HiringStatusID = 2  
		--			--AND CAR.ClientID<>110 
		--			AND CAST( isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
		--				BETWEEN  CAST(ISNULL(@StartDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
		--				AND CAST(ISNULL(@EndDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE))	
				
		--		OR(@HiringStatusID =3 AND  OAM.HiringStatusID = 3 
		--				AND CAST( isnull(oam.ModifiedDate,oam.CreatedDate)  AS DATE) 
		--				BETWEEN  CAST(ISNULL(@StartDate, isnull(oam.ModifiedDate,oam.CreatedDate) ) AS DATE)
		--					AND CAST(ISNULL(@EndDate, isnull(oam.ModifiedDate,oam.CreatedDate) ) AS DATE))	

		--		)
				
			DROP TABLE #UserByLocation
		DROP TABLE #TempClientAccountRequirmentForInPrg
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

