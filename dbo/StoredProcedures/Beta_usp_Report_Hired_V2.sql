CREATE PROCEDURE  [Beta_usp_Report_Hired_V2] 
/*
	Author		:	Haresh Kyada
	Update date	:	02/07/2020
	Description	:	Get Hired Candidate list details...................
 	Parameters	:	Exec [Beta_usp_Report_Hired]   1,5000,0,N'2020-01-01',N'2020-12-31',null,1
	
--Update History :-
------------------------------------------------------------------------------------------------------
--SrNo. UpdatedDate           UpdatedBy            Description
--1.    05-APR-2024		      Shailesh Desai	   Added DirectorServiceDelivery - CAB ID 10382

Declare
*/
	 @PageNo INT = 1
	,@PageSize INT = 10
	,@FilterBy INT = 0
	,@StartDate DATETIME = NULL --N'2020-01-01'
	,@EndDate DATETIME = NULL  --N'2020-12-31'
	,@ClientIDs VARCHAR(2000)=NULL
	,@CompanyID TINYINT=1	
	,@CountryID INT = 0
AS       
BEGIN          
	BEGIN          
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110
		
		--SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
		--	inner join UserPermission UM WITH(NOLOCK)
		--		ON UM.PermissionID=P.PermissionID 
		--WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID

		DECLARE @IsClient INT=0
		IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')
			BEGIN
				SET	@IsClient = 1;
			END
		
		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			END
			
		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE();
			END

		IF (@CountryID = 0)
			BEGIN
				SET @CountryID = NULL
			END

		EXEC Beta_usp_Report_Hired_Count_V2  @StartDate,@EndDate,@ClientIDs,@CompanyID,@CountryID
		
		IF @FilterBy = 1 
			BEGIN
				SELECT StatusText=1,
				OAM.BillRateFromClient,
				OAM.PayRateToCandidate,
				HSM.HiringStatusText as 'HiringStatus',
				OAM.CreatedDate OAMCDate,
				OAM.ModifiedDate OAMMDate,
				'' EMDate,
				OAM.OfferAcceptedStartDate,
				Ms.ActionTakenDate,
				CM.ClientName,
				RM.RequirementCode,
				RM.RequirementOpenDate,
				HiringManager=Isnull(chms.ClientHiringManagerName,'Pending')
				,HiringManagerEmail=chms.Email
				,HiringManagerPhone=stuff(stuff(chms.Phone, 4, 0, '-'), 8, 0, '-')	
				,JTM.JobTitleText,
				--RCname.DisplayUserName as RecruiterName,
				RecruiterName = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
							INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
							WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3),
				ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,
				CC.CandidateID,
				RM.RequirementID,
				ACname.DisplayUserName as 'AccountManager',
				SDMname.DisplayUserName as 'ServiceDeliveryManager',
				DSDname.DisplayUserName as 'DirectorServiceDelivery',
				CatM.CategoryName as RequirementCategory,-- Added by Nehal for Export
				ExemptOT = (SELECT TOP 1 ExemptOverTimeRate 
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID) -- Added by Nehal for Exempt OT
				,ExemptStatus = ISNULL((SELECT TOP 1  CASE WHEN IsExempt = 1 THEN 'Exempt' ELSE 'Non-exempt' END
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID),'--') -- Added by Shailesh for Exempt Status
				,ISNULL(PNM.PortalNameText,'--') AS PortalNameText
				,ISNULL(SGM.GenderText,gm.GenderText) AS GenderText
				,ISNULL(SHM.HumanRaceText,hrm.HumanRaceText) AS HumanRaceText
				,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
				,enddate.EmploymentEndDate
				,OAM.Comment AS NotHiredComment
				,AD.StateName AS WorklocationState
				,CAD.StateName AS ResidenceState
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(18,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(18,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
				,RCD.RequirementClientCategory AS ClientCategory
				,NULL AS Is401KEnrolled
				,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CC.CandidateID and f.FlagID = 19),'-')
				,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CC.CandidateID),'-')
				,IsVeteran =  CAST(CASE WHEN EXISTS(
				Select 1 from CandidatePortal CPP WITH(NOLOCK) Where CPP.PortalNameID in (11,12,17) and CPP.CandidateID = CC.CandidateID)
				    THEN 1 
				    WHEN EXISTS(
				Select 1 from CandidateFlag CPF WITH(NOLOCK)  
				    Where CPF.FlagID in (19) and CPF.CandidateID = CC.CandidateID) THEN 1 
				    ELSE 0 END as BIT ) 
				,RM.JobTypeID as JobTypeID
				,COUNTRY.CountryName AS [Country]
				,EM.EthnicityText
				,DM.DisabilityText
				,VSM.VeteranServeText 
			from  OfferAcceptedMaster OAM WITH(NOLOCK)	
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
				ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)
				ON MS.MultipleSelectionID=OAT.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK)
				ON S.SelectionID=MS.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=S.RequirementID
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
				ON JTM.JobTitleID=RM.JobTitleID
			INNER JOIN ClientMaster CM WITH(NOLOCK)
				ON CM.ClientID=RM.ClientID
			INNER JOIN CategoryMaster CatM WITH (NOLOCK)
				ON CatM.CategoryID = RM.CategoryID 
			INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)
				ON RUT.RequirementID=RM.RequirementID
			LEFT OUTER JOIN UserMaster RCName WITH(NOLOCK)
				ON RCName.UserID=RUT.ResourceCoordinator
			LEFT OUTER JOIN UserMaster ACname WITH(NOLOCK)
				ON ACname.UserID=RUT.AccountManager
			LEFT OUTER JOIN UserMaster SDMname WITH(NOLOCK)
				ON SDMname.UserID=RUT.SDMID
			LEFT OUTER JOIN UserMaster DSDname WITH(NOLOCK)
				ON DSDname.UserID=RUT.DSDID
			INNER JOIN CandidateMaster CC WITH(NOLOCK)
				ON CC.CandidateID=S.CandidateID
			INNER JOIN SingleSelection SS WITH(NOLOCK)
				ON SS.SelectionID=S.SelectionID
			INNER JOIN ActionMaster AM WITH(NOLOCK)
				ON AM.ActionID=SS.ActionID
			INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)
				ON HSM.HiringStatusID=OAM.HiringStatusID
			LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)
				ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
			LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK)
				ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
			LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK)
				ON CP.CandidateID=CC.CandidateID
			LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK)
				ON PNM.PortalNameID=CP.PortalNameID
			LEFT JOIN Employment E WITH (NOLOCK) 
				ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
			LEFT JOIN GenderMaster GM WITH (NOLOCK) 
				ON GM.GenderID=E.GenderID
			LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) 
				ON HRM.HumanRaceID=E.HumanRaceID
			LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
						ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
						FROM EmploymentEnd)enddate 
					ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
			LEFT JOIN RequirementLocation RL WITH (NOLOCK)
				ON RL.RequirementID = RM.RequirementID
			LEFT JOIN vw_AddressDetail AD WITH (NOLOCK) 
				ON AD.AddressID = RL.AddressID
			LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK)
				ON CCT.CandidateID =CC.CandidateID
			LEFT JOIN vw_AddressDetail CAD WITH (NOLOCK)
				ON CAD.AddressID = CCT.AddressID
			LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK)
				ON RCD.RequirementID = RM.RequirementID
			LEFT JOIN ( SELECT MAX(rhtxn.ClientHiringManagerID) as ClientHiringManagerID,RequirementID 
				FROM RequirementHiringManagerTxn  rhTxn WITH(NOLOCK) 
				GROUP By RequirementID				
			)hiring on hiring.RequirementID=rm.RequirementID
			left join ClientHiringManagerMaster chms with(nolock)
				on chms.ClientHiringManagerID=hiring.ClientHiringManagerID
			INNER JOIN CountryMaster COUNTRY WITH(NOLOCK)
					ON COUNTRY.CountryID = RM.CountryID
					--Added By Shailesh Desai On 19 May 2023				
				LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK) ON CET.CandidateID = S.CandidateID
				LEFT JOIN EthnicityMaster EM WITH(NOLOCK) ON EM.EthnicityID = CET.EthnicityID				
				LEFT JOIN CandidateDisabilityTxn CDT WITH(NOLOCK) ON CDT.CandidateID = S.CandidateID
				LEFT JOIN DisabilityMaster DM WITH(NOLOCK) ON DM.DisabilityID = CDT.DisabilityID
				LEFT JOIN CandidateVeteranServeTxn CVT WITH(NOLOCK) ON CVT.CandidateID = S.CandidateID
				LEFT JOIN VeteranServeMaster VSM WITH(NOLOCK) ON VSM.VeteranServeID = CVT.VeteranServeID
				LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) ON CGT.CandidateID = S.CandidateID
				LEFT JOIN GenderMaster SGM WITH(NOLOCK) ON SGM.GenderID = CGT.GenderID
				LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) ON CRT.CandidateID = S.CandidateID
				LEFT JOIN HumanRaceMaster SHM WITH(NOLOCK) ON SHM.HumanRaceID = CRT.HumanRaceID
			WHERE ss.CompanyID=@CompanyID 
				AND ( CAST( OAM.CreatedDate AS DATE) 
						BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
								AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)	AND OAM.HiringStatusID = 1)
				---AND EPSD.EmploymentProjectStatusMasterID is null
				AND SS.ActionID =  7 								
				AND Ms.ActionTaken = 7
				AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
				AND CM.ClientID <> @InHouseClientID	
				AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)
			END
		ELSE IF @FilterBy = 2  -----(2 = Hired)
			BEGIN		
			SELECT StatusText=2,
				OAM.BillRateFromClient,
				OAM.PayRateToCandidate,
				CASE WHEN EPSM.EmploymentProjectStatusText = 'Current' THEN 'Hired' ELSE EPSM.EmploymentProjectStatusText END as 'HiringStatus',
				OAM.CreatedDate OAMCDate,
				OAM.ModifiedDate OAMMDate,
				E.EmploymentStartDate EMDate,
				OAM.OfferAcceptedStartDate,
				Ms.ActionTakenDate,
				CM.ClientName,
				RM.RequirementCode,
				RM.RequirementOpenDate,
				HiringManager=Isnull(chms.ClientHiringManagerName,'Pending')
				,HiringManagerEmail=chms.Email
				,HiringManagerPhone=stuff(stuff(chms.Phone, 4, 0, '-'), 8, 0, '-')	
				,JTM.JobTitleText,
				--RCname.DisplayUserName as RecruiterName,
				RecruiterName = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
							INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
							WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3),
				ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,
				CC.CandidateID,
				RM.RequirementID,
				ACname.DisplayUserName as 'AccountManager',
				SDMname.DisplayUserName as 'ServiceDeliveryManager',
				DSDname.DisplayUserName as 'DirectorServiceDelivery',
				CatM.CategoryName as RequirementCategory, -- Added by Nehal for Export
				ExemptOT = (SELECT TOP 1 ExemptOverTimeRate 
						FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID) -- Added by Nehal for Exempt OT
				,ExemptStatus = ISNULL((SELECT TOP 1  CASE WHEN IsExempt = 1 THEN 'Exempt' ELSE 'Non-exempt' END
						FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID),'--') -- Added by Shailesh for Exempt Status
				,ISNULL(PNM.PortalNameText,'--') AS PortalNameText
				,ISNULL(SGM.GenderText,gm.GenderText) AS GenderText
				,ISNULL(SHM.HumanRaceText,hrm.HumanRaceText) AS HumanRaceText
				,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
				,enddate.EmploymentEndDate
				,OAM.Comment AS NotHiredComment
				,AD.StateName AS Worklocationstate
				,CAD.StateName AS Residencestate
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(18,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(18,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
				,RCD.RequirementClientCategory AS ClientCategory
				,Is401KEnrolled = (SELECT FlagID FROM CandidateFlag CF WITH(NOLOCK) WHERE CF.FlagID = 6 AND CF.CandidateID = CC.CandidateID)  ---------- Eligible for 401K -------
				,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CC.CandidateID and f.FlagID = 19),'-')
				,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CC.CandidateID),'-')
				,IsVeteran =  CAST(CASE WHEN EXISTS(
				Select 1 from CandidatePortal CPP WITH(NOLOCK) Where CPP.PortalNameID in (11,12,17) and CPP.CandidateID = CC.CandidateID)
				    THEN 1 
				    WHEN EXISTS(
				Select 1 from CandidateFlag CPF WITH(NOLOCK)  
				    Where CPF.FlagID in (19) and CPF.CandidateID = CC.CandidateID) THEN 1 
				    ELSE 0 END as BIT ) 
				    ,RM.JobTypeID as JobTypeID
					,COUNTRY.CountryName AS [Country] 
					,EM.EthnicityText
				,DM.DisabilityText
				,VSM.VeteranServeText
			from  OfferAcceptedMaster OAM WITH(NOLOCK)	
				INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
					ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
				INNER JOIN MultipleSelection MS WITH(NOLOCK)
					ON MS.MultipleSelectionID=OAT.MultipleSelectionID
				INNER JOIN Selection S WITH(NOLOCK)
					ON S.SelectionID=MS.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.RequirementID=S.RequirementID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
					ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN ClientMaster CM WITH(NOLOCK)
					ON CM.ClientID=RM.ClientID
				INNER JOIN CategoryMaster CatM WITH (NOLOCK)
					ON CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export
				INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)
					ON RUT.RequirementID=RM.RequirementID
				LEFT OUTER JOIN UserMaster RCName WITH(NOLOCK)
					ON RCName.UserID=RUT.ResourceCoordinator
				LEFT OUTER JOIN UserMaster ACname WITH(NOLOCK)
					ON ACname.UserID=RUT.AccountManager
				LEFT OUTER JOIN UserMaster SDMname WITH(NOLOCK)
					ON SDMname.UserID=RUT.SDMID
				LEFT OUTER JOIN UserMaster DSDname WITH(NOLOCK)
					ON DSDname.UserID=RUT.DSDID
				INNER JOIN CandidateMaster CC WITH(NOLOCK)
					ON CC.CandidateID=S.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK)
					ON SS.SelectionID=S.SelectionID
				INNER JOIN ActionMaster AM WITH(NOLOCK)
					ON AM.ActionID=SS.ActionID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)				on HSM.HiringStatusID=OAM.HiringStatusID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
				LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID=CC.CandidateID
				LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK) ON PNM.PortalNameID=CP.PortalNameID
				LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID
				LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID=E.HumanRaceID
				LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
						ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
						FROM EmploymentEnd)enddate 
					ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
				LEFT JOIN vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID
				LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK) ON CCT.CandidateID =CC.CandidateID
				LEFT JOIN vw_AddressDetail CAD WITH (NOLOCK) ON CAD.AddressID = CCT.AddressID
				LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) ON RCD.RequirementID = RM.RequirementID
				
				LEFT JOIN ( SELECT MAX(rhtxn.ClientHiringManagerID) as ClientHiringManagerID,RequirementID 
				FROM RequirementHiringManagerTxn  rhTxn WITH(NOLOCK) 
				GROUP By RequirementID				
			)hiring on hiring.RequirementID=rm.RequirementID
			left join ClientHiringManagerMaster chms with(nolock)
				on chms.ClientHiringManagerID=hiring.ClientHiringManagerID
				INNER JOIN CountryMaster COUNTRY WITH(NOLOCK)
					ON COUNTRY.CountryID = RM.CountryID
					--Added By Shailesh Desai On 19 May 2023				
				LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK) ON CET.CandidateID = S.CandidateID
				LEFT JOIN EthnicityMaster EM WITH(NOLOCK) ON EM.EthnicityID = CET.EthnicityID				
				LEFT JOIN CandidateDisabilityTxn CDT WITH(NOLOCK) ON CDT.CandidateID = S.CandidateID
				LEFT JOIN DisabilityMaster DM WITH(NOLOCK) ON DM.DisabilityID = CDT.DisabilityID
				LEFT JOIN CandidateVeteranServeTxn CVT WITH(NOLOCK) ON CVT.CandidateID = S.CandidateID
				LEFT JOIN VeteranServeMaster VSM WITH(NOLOCK) ON VSM.VeteranServeID = CVT.VeteranServeID
				LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) ON CGT.CandidateID = S.CandidateID
				LEFT JOIN GenderMaster SGM WITH(NOLOCK) ON SGM.GenderID = CGT.GenderID
				LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) ON CRT.CandidateID = S.CandidateID
				LEFT JOIN HumanRaceMaster SHM WITH(NOLOCK) ON SHM.HumanRaceID = CRT.HumanRaceID
				WHERE  ss.CompanyID=@CompanyID 
					AND  CAST( ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
								BETWEEN  CAST(ISNULL(@StartDate, ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) ) AS DATE)
									AND CAST(ISNULL(@EndDate, ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) ) AS DATE)	
					AND OAM.HiringStatusID = 2
					AND SS.ActionID =  7 								
					AND Ms.ActionTaken = 7
					AND CM.ClientID <> @InHouseClientID
					AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
					AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)
			END
		ELSE IF @FilterBy = 3  -----(3 = Not Hired)
			BEGIN	
			SELECT StatusText=3,
				OAM.BillRateFromClient,
				OAM.PayRateToCandidate,
				HSM.HiringStatusText as 'HiringStatus',
				OAM.CreatedDate OAMCDate,
				OAM.ModifiedDate OAMMDate,
				'' EMDate,
				OAM.OfferAcceptedStartDate,
				Ms.ActionTakenDate,
				CM.ClientName,
				RM.RequirementCode,
				RM.RequirementOpenDate,
				HiringManager=Isnull(chms.ClientHiringManagerName,'Pending')
				,HiringManagerEmail=chms.Email
				,HiringManagerPhone=stuff(stuff(chms.Phone, 4, 0, '-'), 8, 0, '-')	
				,JTM.JobTitleText,				
				RecruiterName = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
							INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
							WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3),
				ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,
				CC.CandidateID,
				RM.RequirementID,
				ACname.DisplayUserName as 'AccountManager',
				SDMname.DisplayUserName as 'ServiceDeliveryManager',
				DSDname.DisplayUserName as 'DirectorServiceDelivery',
				CatM.CategoryName as RequirementCategory,-- Added by Nehal for Export
				ExemptOT = (SELECT TOP 1 ExemptOverTimeRate 
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID) -- Added by Nehal for Exempt OT
				,ExemptStatus = ISNULL((SELECT TOP 1  CASE WHEN IsExempt = 1 THEN 'Exempt' ELSE 'Non-exempt' END
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID),'--') -- Added by Shailesh for Exempt Status
				,ISNULL(PNM.PortalNameText,'--') AS PortalNameText
				,ISNULL(SGM.GenderText,gm.GenderText) AS GenderText
				,ISNULL(SHM.HumanRaceText,hrm.HumanRaceText) AS HumanRaceText
				,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
				,enddate.EmploymentEndDate
				,OAM.Comment AS NotHiredComment
				,AD.StateName AS Worklocationstate
				,CAD.StateName AS Residencestate
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(18,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(18,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
				,RCD.RequirementClientCategory AS ClientCategory
				,NULL AS Is401KEnrolled
				,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CC.CandidateID and f.FlagID = 19),'-')
				,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CC.CandidateID),'-')
				,IsVeteran =  CAST(CASE WHEN EXISTS(
				Select 1 from CandidatePortal CPP WITH(NOLOCK) Where CPP.PortalNameID in (11,12,17) and CPP.CandidateID = CC.CandidateID)
				    THEN 1 
				    WHEN EXISTS(
				Select 1 from CandidateFlag CPF WITH(NOLOCK)  
				    Where CPF.FlagID in (19) and CPF.CandidateID = CC.CandidateID) THEN 1 
				    ELSE 0 END as BIT ) 	
				    ,RM.JobTypeID as JobTypeID	
					,COUNTRY.CountryName AS [Country] 
					,EM.EthnicityText
				,DM.DisabilityText
				,VSM.VeteranServeText
			from  OfferAcceptedMaster OAM WITH(NOLOCK)	
				INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
					ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
				INNER JOIN MultipleSelection MS WITH(NOLOCK)
					ON MS.MultipleSelectionID=OAT.MultipleSelectionID
				INNER JOIN Selection S WITH(NOLOCK)
					ON S.SelectionID=MS.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.RequirementID=S.RequirementID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
					ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN ClientMaster CM WITH(NOLOCK)
					ON CM.ClientID=RM.ClientID
				INNER JOIN CategoryMaster CatM WITH (NOLOCK)
					ON CatM.CategoryID = RM.CategoryID
				INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)
					ON RUT.RequirementID=RM.RequirementID
				LEFT OUTER JOIN UserMaster RCName WITH(NOLOCK)
					ON RCName.UserID=RUT.ResourceCoordinator
				LEFT OUTER JOIN UserMaster ACname WITH(NOLOCK)
					ON ACname.UserID=RUT.AccountManager
				LEFT OUTER JOIN UserMaster SDMname WITH(NOLOCK)
					ON SDMname.UserID=RUT.SDMID
				LEFT OUTER JOIN UserMaster DSDname WITH(NOLOCK)
					ON DSDname.UserID=RUT.DSDID
				INNER JOIN CandidateMaster CC WITH(NOLOCK)
					ON CC.CandidateID=S.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK)
					ON SS.SelectionID=S.SelectionID
				INNER JOIN ActionMaster AM WITH(NOLOCK)
					ON AM.ActionID=SS.ActionID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)
					ON HSM.HiringStatusID=OAM.HiringStatusID
				LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)
					ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK)
					ON CP.CandidateID=CC.CandidateID
				LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK)
					ON PNM.PortalNameID=CP.PortalNameID
				LEFT JOIN Employment E WITH (NOLOCK) 
					ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT JOIN GenderMaster GM WITH (NOLOCK)
					ON GM.GenderID=E.GenderID
				LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK)
					ON HRM.HumanRaceID=E.HumanRaceID
				LEFT OUTER JOIN (
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							FROM EmploymentEnd)enddate 
						ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
				LEFT JOIN RequirementLocation RL WITH (NOLOCK)
					ON RL.RequirementID = RM.RequirementID
				LEFT JOIN vw_AddressDetail AD WITH (NOLOCK) 
					ON AD.AddressID = RL.AddressID
				LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK)
					ON CCT.CandidateID =CC.CandidateID
				LEFT JOIN vw_AddressDetail CAD WITH (NOLOCK)
					ON CAD.AddressID = CCT.AddressID
				LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK)
					ON RCD.RequirementID = RM.RequirementID
				LEFT JOIN ( SELECT MAX(rhtxn.ClientHiringManagerID) as ClientHiringManagerID,RequirementID 
				FROM RequirementHiringManagerTxn  rhTxn WITH(NOLOCK) 
				GROUP By RequirementID				
			)hiring on hiring.RequirementID=rm.RequirementID
			left join ClientHiringManagerMaster chms with(nolock)
				on chms.ClientHiringManagerID=hiring.ClientHiringManagerID
				INNER JOIN CountryMaster COUNTRY WITH(NOLOCK)
					ON COUNTRY.CountryID = RM.CountryID
					--Added By Shailesh Desai On 19 May 2023				
				LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK) ON CET.CandidateID = S.CandidateID
				LEFT JOIN EthnicityMaster EM WITH(NOLOCK) ON EM.EthnicityID = CET.EthnicityID				
				LEFT JOIN CandidateDisabilityTxn CDT WITH(NOLOCK) ON CDT.CandidateID = S.CandidateID
				LEFT JOIN DisabilityMaster DM WITH(NOLOCK) ON DM.DisabilityID = CDT.DisabilityID
				LEFT JOIN CandidateVeteranServeTxn CVT WITH(NOLOCK) ON CVT.CandidateID = S.CandidateID
				LEFT JOIN VeteranServeMaster VSM WITH(NOLOCK) ON VSM.VeteranServeID = CVT.VeteranServeID
				LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) ON CGT.CandidateID = S.CandidateID
				LEFT JOIN GenderMaster SGM WITH(NOLOCK) ON SGM.GenderID = CGT.GenderID
				LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) ON CRT.CandidateID = S.CandidateID
				LEFT JOIN HumanRaceMaster SHM WITH(NOLOCK) ON SHM.HumanRaceID = CRT.HumanRaceID
				WHERE  ss.CompanyID=@CompanyID 
					AND ( CAST( ISNULL(oam.ModifiedDate,oam.CreatedDate)  AS DATE) 
					BETWEEN  CAST(ISNULL(@StartDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)
						AND CAST(ISNULL(@EndDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)	
					AND OAM.HiringStatusID = 3)
					AND SS.ActionID =  7 								
					AND Ms.ActionTaken = 7
					AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
					AND CM.ClientID <> @InHouseClientID
					AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)
			END
		ELSE IF @FilterBy = 4  -----(4 = Concluded)
			BEGIN
			SELECT  StatusText=4,
				OAM.BillRateFromClient,
				OAM.PayRateToCandidate,
				ems.EmploymentProjectStatusText as 'HiringStatus' ,
				OAM.CreatedDate OAMCDate,
				OAM.ModifiedDate OAMMDate,
				E.ModifiedDate EMDate,
				OAM.OfferAcceptedStartDate,
				Ms.ActionTakenDate,
				CLI.ClientName,
				RM.RequirementCode,
				RM.RequirementOpenDate,
				HiringManager=Isnull(chms.ClientHiringManagerName,'Pending')
				,HiringManagerEmail=chms.Email
				,HiringManagerPhone=stuff(stuff(chms.Phone, 4, 0, '-'), 8, 0, '-')	
				,JTM.JobTitleText,
				--RCname.DisplayUserName as RecruiterName,
				RecruiterName = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
							INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
							WHERE Mss.SelectionID= SS.SelectionID and mss.ActionTaken = 3),
				ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,
				CM.CandidateID,
				RM.RequirementID,
				AM.DisplayUserName as 'AccountManager',
				SDMname.DisplayUserName as 'ServiceDeliveryManager',
				DSDname.DisplayUserName as 'DirectorServiceDelivery',
				CatM.CategoryName as RequirementCategory,-- Added by Nehal for Export
				ExemptOT = (SELECT TOP 1 ExemptOverTimeRate 
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = eOTxn.EmploymentOATXNID) -- Added by Nehal for Exempt OT
				,ExemptStatus = ISNULL((SELECT TOP 1  CASE WHEN IsExempt = 1 THEN 'Exempt' ELSE 'Non-exempt' END
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = eOTxn.EmploymentOATXNID),'--') -- Added by Shailesh for Exempt Status
				,ISNULL(PNM.PortalNameText,'--') AS PortalNameText
				,ISNULL(SGM.GenderText,gm.GenderText) AS GenderText
				,ISNULL(SHM.HumanRaceText,hrm.HumanRaceText) AS HumanRaceText
				,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
				,enddate.EmploymentEndDate
				,OAM.Comment AS NotHiredComment
				,AD.StateName AS Worklocationstate
				,CAD.StateName AS Residencestate
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(18,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(18,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
				,RCD.RequirementClientCategory AS ClientCategory
				,Is401KEnrolled = (SELECT FlagID FROM CandidateFlag CF WITH(NOLOCK) WHERE CF.FlagID = 6 AND CF.CandidateID = CM.CandidateID)  ---------- Eligible for 401K -------
				,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CM.CandidateID and f.FlagID = 19),'-')
				,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CM.CandidateID),'-')
				,IsVeteran =  CAST(CASE WHEN EXISTS(
				Select 1 from CandidatePortal CPP WITH(NOLOCK) Where CPP.PortalNameID in (11,12,17) and CPP.CandidateID = CM.CandidateID)
				    THEN 1 
				    WHEN EXISTS(
				Select 1 from CandidateFlag CPF WITH(NOLOCK)  
				    Where CPF.FlagID in (19) and CPF.CandidateID = CM.CandidateID) THEN 1 
				    ELSE 0 END as BIT ) 		
				    ,RM.JobTypeID as JobTypeID	
					,COUNTRY.CountryName AS [Country] 
					,EM.EthnicityText
				,DM.DisabilityText
				,VSM.VeteranServeText
			FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
				INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
					ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) 
					ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
						AND MS.ActionTaken=7
				INNER JOIN Selection SS WITH(NOLOCK)
					ON SS.SelectionID=MS.SelectionID
				INNER JOIN SingleSelection SLS WITH(NOLOCK)	
					ON SLS.SelectionID=SS.SelectionID
				INNER JOIN ActionMaster ATM WITH (NOLOCK) 
					ON SLS.ActionID = ATM.ActionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK)
					ON CM.CandidateID=SS.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.RequirementID=SS.RequirementID
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) 
					ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN CategoryMaster CatM WITH (NOLOCK) on CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)		
					on OAM.OfferAcceptedID = oTxn.OfferAcceptedID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)	
					on HSM.HiringStatusID=OAM.HiringStatusID

				INNER JOIN ClientMaster CLI WITH(NOLOCK)
					ON CLI.ClientID=RM.ClientID
				LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)
					ON RVM.RequirementID=RM.RequirementID
				LEFT JOIN CandidateContactTxn CCT WITH(NOLOCK)
					ON CCT.CandidateID=cm.CandidateID
				LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
					ON RUT.RequirementID=RM.RequirementID
				LEFT OUTER JOIN UserMaster AM WITH (NOLOCK)
					ON AM.UserID=RUT.AccountManager
				LEFT OUTER JOIN UserMaster SDMname WITH(NOLOCK)
					ON SDMname.UserID=RUT.SDMID
				LEFT OUTER JOIN UserMaster DSDname WITH(NOLOCK)
					ON DSDname.UserID=RUT.DSDID
				LEFT JOIN Employment E WITH (NOLOCK)
					ON eOTxn.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT JOIN GenderMaster GM WITH (NOLOCK)
					ON GM.GenderID=E.GenderID
				LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK)
					ON HRM.HumanRaceID=E.HumanRaceID
				LEFT OUTER JOIN (
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							FROM EmploymentEnd)enddate 
						ON enddate.EmploymentOATXNID = eOTxn.EmploymentOATXNID and enddate.destrank = 1
				INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
					ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) 
					ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK)
					ON CP.CandidateID=CM.CandidateID
				LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK) 
					ON PNM.PortalNameID=CP.PortalNameID
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
					ON RL.RequirementID = RM.RequirementID
				LEFT JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) 
					ON AD.AddressID = RL.AddressID						
				LEFT JOIN Beta_vw_AddressDetail CAD WITH (NOLOCK)
					ON CAD.AddressID = CCT.AddressID
				LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) 
					ON RCD.RequirementID = RM.RequirementID
				LEFT JOIN ( SELECT MAX(rhtxn.ClientHiringManagerID) as ClientHiringManagerID,RequirementID 
				FROM RequirementHiringManagerTxn  rhTxn WITH(NOLOCK) 
				GROUP By RequirementID				
			)hiring on hiring.RequirementID=rm.RequirementID
			left join ClientHiringManagerMaster chms with(nolock)
				on chms.ClientHiringManagerID=hiring.ClientHiringManagerID
				INNER JOIN CountryMaster COUNTRY WITH(NOLOCK)
					ON COUNTRY.CountryID = RM.CountryID
					--Added By Shailesh Desai On 19 May 2023				
				LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK) ON CET.CandidateID = SS.CandidateID
				LEFT JOIN EthnicityMaster EM WITH(NOLOCK) ON EM.EthnicityID = CET.EthnicityID				
				LEFT JOIN CandidateDisabilityTxn CDT WITH(NOLOCK) ON CDT.CandidateID = SS.CandidateID
				LEFT JOIN DisabilityMaster DM WITH(NOLOCK) ON DM.DisabilityID = CDT.DisabilityID
				LEFT JOIN CandidateVeteranServeTxn CVT WITH(NOLOCK) ON CVT.CandidateID = SS.CandidateID
				LEFT JOIN VeteranServeMaster VSM WITH(NOLOCK) ON VSM.VeteranServeID = CVT.VeteranServeID
				LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) ON CGT.CandidateID = SS.CandidateID
				LEFT JOIN GenderMaster SGM WITH(NOLOCK) ON SGM.GenderID = CGT.GenderID
				LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) ON CRT.CandidateID = SS.CandidateID
				LEFT JOIN HumanRaceMaster SHM WITH(NOLOCK) ON SHM.HumanRaceID = CRT.HumanRaceID
				WHERE  ss.CompanyID=@CompanyID 
					AND  EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
					AND CAST( ISNULL(enddate.EmploymentEndDate, E.ModifiedDate)  AS DATE) 
						BETWEEN  CAST(ISNULL(@StartDate, ISNULL(enddate.EmploymentEndDate, E.ModifiedDate) ) AS DATE)
					AND CAST(ISNULL(@EndDate, ISNULL(enddate.EmploymentEndDate, E.ModifiedDate) ) AS DATE)			
				AND CLI.ClientID <> @InHouseClientID
				AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
				AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)
			END

		ELSE If(@FilterBy=0)
			BEGIN
				SELECT StatusText=1,
				OAM.BillRateFromClient,
				OAM.PayRateToCandidate,
				HSM.HiringStatusText as 'HiringStatus',
				OAM.CreatedDate OAMCDate,
				OAM.ModifiedDate OAMMDate,
				'' EMDate,
				OAM.OfferAcceptedStartDate,
				Ms.ActionTakenDate,
				CM.ClientName,
				RM.RequirementCode,
				RM.RequirementOpenDate,
				HiringManager=Isnull(chms.ClientHiringManagerName,'Pending')
				,HiringManagerEmail=chms.Email
				,HiringManagerPhone=stuff(stuff(chms.Phone, 4, 0, '-'), 8, 0, '-')	
				,JTM.JobTitleText,
				--RCname.DisplayUserName as RecruiterName,
				RecruiterName = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
							INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
							WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3),
				ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,
				CC.CandidateID,
				RM.RequirementID,
				ACname.DisplayUserName as 'AccountManager',
				SDMname.DisplayUserName as 'ServiceDeliveryManager',
				DSDname.DisplayUserName as 'DirectorServiceDelivery',
				CatM.CategoryName as RequirementCategory,-- Added by Nehal for Export
				ExemptOT = (SELECT TOP 1 ExemptOverTimeRate 
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID) -- Added by Nehal for Exempt OT
				,ExemptStatus = ISNULL((SELECT TOP 1  CASE WHEN IsExempt = 1 THEN 'Exempt' ELSE 'Non-exempt' END
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID),'--') -- Added by Shailesh for Exempt Status
				,ISNULL(PNM.PortalNameText,'--') AS PortalNameText
				,ISNULL(SGM.GenderText,gm.GenderText) AS GenderText
				,ISNULL(SHM.HumanRaceText,hrm.HumanRaceText) AS HumanRaceText
				,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
				,enddate.EmploymentEndDate
				,OAM.Comment AS NotHiredComment
				,AD.StateName AS WorklocationState
				,CAD.StateName AS ResidenceState
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(18,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(18,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
				,RCD.RequirementClientCategory AS ClientCategory
				,NULL AS Is401KEnrolled
				,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CC.CandidateID and f.FlagID = 19),'-')
				,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CC.CandidateID),'-')
				,IsVeteran =  CAST(CASE WHEN EXISTS(
				Select 1 from CandidatePortal CPP WITH(NOLOCK) Where CPP.PortalNameID in (11,12,17) and CPP.CandidateID = CC.CandidateID)
				    THEN 1 
				    WHEN EXISTS(
				Select 1 from CandidateFlag CPF WITH(NOLOCK)  
				    Where CPF.FlagID in (19) and CPF.CandidateID = CC.CandidateID) THEN 1 
				    ELSE 0 END as BIT ) 	
				   ,RM.JobTypeID as JobTypeID	
				   ,COUNTRY.CountryName AS [Country] 
				   ,EM.EthnicityText
				,DM.DisabilityText
				,VSM.VeteranServeText
			from  OfferAcceptedMaster OAM WITH(NOLOCK)	
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
				ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)
				ON MS.MultipleSelectionID=OAT.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK)
				ON S.SelectionID=MS.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=S.RequirementID
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
				ON JTM.JobTitleID=RM.JobTitleID
			INNER JOIN ClientMaster CM WITH(NOLOCK)
				ON CM.ClientID=RM.ClientID
			INNER JOIN CategoryMaster CatM WITH (NOLOCK)
				ON CatM.CategoryID = RM.CategoryID 
			INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)
				ON RUT.RequirementID=RM.RequirementID
			LEFT OUTER JOIN UserMaster RCName WITH(NOLOCK)
				ON RCName.UserID=RUT.ResourceCoordinator
			LEFT OUTER JOIN UserMaster ACname WITH(NOLOCK)
				ON ACname.UserID=RUT.AccountManager
			LEFT OUTER JOIN UserMaster SDMname WITH(NOLOCK)
					ON SDMname.UserID=RUT.SDMID
				LEFT OUTER JOIN UserMaster DSDname WITH(NOLOCK)
					ON DSDname.UserID=RUT.DSDID
			INNER JOIN CandidateMaster CC WITH(NOLOCK)
				ON CC.CandidateID=S.CandidateID
			INNER JOIN SingleSelection SS WITH(NOLOCK)
				ON SS.SelectionID=S.SelectionID
			INNER JOIN ActionMaster AM WITH(NOLOCK)
				ON AM.ActionID=SS.ActionID
			INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)
				ON HSM.HiringStatusID=OAM.HiringStatusID
			LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)
				ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
			LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK)
				ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
			LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK)
				ON CP.CandidateID=CC.CandidateID
			LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK)
				ON PNM.PortalNameID=CP.PortalNameID
			LEFT JOIN Employment E WITH (NOLOCK) 
				ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
			LEFT JOIN GenderMaster GM WITH (NOLOCK) 
				ON GM.GenderID=E.GenderID
			LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) 
				ON HRM.HumanRaceID=E.HumanRaceID
			LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
						ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
						FROM EmploymentEnd)enddate 
					ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
			LEFT JOIN RequirementLocation RL WITH (NOLOCK)
				ON RL.RequirementID = RM.RequirementID
			LEFT JOIN vw_AddressDetail AD WITH (NOLOCK) 
				ON AD.AddressID = RL.AddressID
			LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK)
				ON CCT.CandidateID =CC.CandidateID
			LEFT JOIN vw_AddressDetail CAD WITH (NOLOCK)
				ON CAD.AddressID = CCT.AddressID
			LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK)
				ON RCD.RequirementID = RM.RequirementID
			LEFT JOIN ( SELECT MAX(rhtxn.ClientHiringManagerID) as ClientHiringManagerID,RequirementID 
				FROM RequirementHiringManagerTxn  rhTxn WITH(NOLOCK) 
				GROUP By RequirementID				
			)hiring on hiring.RequirementID=rm.RequirementID
			left join ClientHiringManagerMaster chms with(nolock)
				on chms.ClientHiringManagerID=hiring.ClientHiringManagerID
			INNER JOIN CountryMaster COUNTRY WITH(NOLOCK)
					ON COUNTRY.CountryID = RM.CountryID
					--Added By Shailesh Desai On 19 May 2023				
				LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK) ON CET.CandidateID = S.CandidateID
				LEFT JOIN EthnicityMaster EM WITH(NOLOCK) ON EM.EthnicityID = CET.EthnicityID				
				LEFT JOIN CandidateDisabilityTxn CDT WITH(NOLOCK) ON CDT.CandidateID = S.CandidateID
				LEFT JOIN DisabilityMaster DM WITH(NOLOCK) ON DM.DisabilityID = CDT.DisabilityID
				LEFT JOIN CandidateVeteranServeTxn CVT WITH(NOLOCK) ON CVT.CandidateID = S.CandidateID
				LEFT JOIN VeteranServeMaster VSM WITH(NOLOCK) ON VSM.VeteranServeID = CVT.VeteranServeID
				LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) ON CGT.CandidateID = S.CandidateID
				LEFT JOIN GenderMaster SGM WITH(NOLOCK) ON SGM.GenderID = CGT.GenderID
				LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) ON CRT.CandidateID = S.CandidateID
				LEFT JOIN HumanRaceMaster SHM WITH(NOLOCK) ON SHM.HumanRaceID = CRT.HumanRaceID
			WHERE ss.CompanyID=@CompanyID 
				AND ( CAST( OAM.CreatedDate AS DATE) 
						BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
								AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)	AND OAM.HiringStatusID = 1)
				---AND EPSD.EmploymentProjectStatusMasterID is null
				AND SS.ActionID =  7 	
				AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))			
				AND CM.ClientID <>@InHouseClientID
				AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)
			union all	
			SELECT StatusText=2,
				OAM.BillRateFromClient,
				OAM.PayRateToCandidate,
				CASE WHEN EPSM.EmploymentProjectStatusText = 'Current' THEN 'Hired' ELSE EPSM.EmploymentProjectStatusText END as 'HiringStatus',
				OAM.CreatedDate OAMCDate,
				OAM.ModifiedDate OAMMDate,
				E.EmploymentStartDate EMDate,
				OAM.OfferAcceptedStartDate,
				Ms.ActionTakenDate,
				CM.ClientName,
				RM.RequirementCode,
				RM.RequirementOpenDate,
				HiringManager=Isnull(chms.ClientHiringManagerName,'Pending')
				,HiringManagerEmail=chms.Email
				,HiringManagerPhone=stuff(stuff(chms.Phone, 4, 0, '-'), 8, 0, '-')	
				,JTM.JobTitleText,
				--RCname.DisplayUserName as RecruiterName,
				RecruiterName = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
							INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
							WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3),
				ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,
				CC.CandidateID,
				RM.RequirementID,
				ACname.DisplayUserName as 'AccountManager',
				SDMname.DisplayUserName as 'ServiceDeliveryManager',
				DSDname.DisplayUserName as 'DirectorServiceDelivery',
				CatM.CategoryName as RequirementCategory, -- Added by Nehal for Export
				ExemptOT = (SELECT TOP 1 ExemptOverTimeRate 
						FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID) -- Added by Nehal for Exempt OT
				,ExemptStatus = ISNULL((SELECT TOP 1  CASE WHEN IsExempt = 1 THEN 'Exempt' ELSE 'Non-exempt' END
						FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID),'--') -- Added by Shailesh for Exempt Status
				,ISNULL(PNM.PortalNameText,'--') AS PortalNameText
				,ISNULL(SGM.GenderText,gm.GenderText) AS GenderText
				,ISNULL(SHM.HumanRaceText,hrm.HumanRaceText) AS HumanRaceText
				,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
				,enddate.EmploymentEndDate
				,OAM.Comment AS NotHiredComment
				,AD.StateName AS Worklocationstate
				,CAD.StateName AS Residencestate
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(18,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(18,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
				,RCD.RequirementClientCategory AS ClientCategory
				,Is401KEnrolled = (SELECT FlagID FROM CandidateFlag CF WITH(NOLOCK) WHERE CF.FlagID = 6 AND CF.CandidateID = CC.CandidateID)  ---------- Eligible for 401K -------
				,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CC.CandidateID and f.FlagID = 19),'-')
				,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CC.CandidateID),'-')
				,IsVeteran =  CAST(CASE WHEN EXISTS(
				Select 1 from CandidatePortal CPP WITH(NOLOCK) Where CPP.PortalNameID in (11,12,17) and CPP.CandidateID = CC.CandidateID)
				    THEN 1 
				    WHEN EXISTS(
				Select 1 from CandidateFlag CPF WITH(NOLOCK)  
				    Where CPF.FlagID in (19) and CPF.CandidateID = CC.CandidateID) THEN 1 
				    ELSE 0 END as BIT ) 
				    ,RM.JobTypeID as JobTypeID
					,COUNTRY.CountryName AS [Country]
					,EM.EthnicityText
				,DM.DisabilityText
				,VSM.VeteranServeText 
			from  OfferAcceptedMaster OAM WITH(NOLOCK)	
				INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
					ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
				INNER JOIN MultipleSelection MS WITH(NOLOCK)
					ON MS.MultipleSelectionID=OAT.MultipleSelectionID
				INNER JOIN Selection S WITH(NOLOCK)
					ON S.SelectionID=MS.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.RequirementID=S.RequirementID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
					ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN ClientMaster CM WITH(NOLOCK)
					ON CM.ClientID=RM.ClientID
				INNER JOIN CategoryMaster CatM WITH (NOLOCK)
					ON CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export
				INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)
					ON RUT.RequirementID=RM.RequirementID
				LEFT OUTER JOIN UserMaster RCName WITH(NOLOCK)
					ON RCName.UserID=RUT.ResourceCoordinator
				LEFT OUTER JOIN UserMaster ACname WITH(NOLOCK)
					ON ACname.UserID=RUT.AccountManager
				LEFT OUTER JOIN UserMaster SDMname WITH(NOLOCK)
					ON SDMname.UserID=RUT.SDMID
				LEFT OUTER JOIN UserMaster DSDname WITH(NOLOCK)
					ON DSDname.UserID=RUT.DSDID
				INNER JOIN CandidateMaster CC WITH(NOLOCK)
					ON CC.CandidateID=S.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK)
					ON SS.SelectionID=S.SelectionID
				INNER JOIN ActionMaster AM WITH(NOLOCK)
					ON AM.ActionID=SS.ActionID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)				on HSM.HiringStatusID=OAM.HiringStatusID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
				LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID=CC.CandidateID
				LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK) ON PNM.PortalNameID=CP.PortalNameID
				LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID
				LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID=E.HumanRaceID
				LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
						ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
						FROM EmploymentEnd)enddate 
					ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
				LEFT JOIN vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID
				LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK) ON CCT.CandidateID =CC.CandidateID
				LEFT JOIN vw_AddressDetail CAD WITH (NOLOCK) ON CAD.AddressID = CCT.AddressID
				LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) ON RCD.RequirementID = RM.RequirementID
				
				LEFT JOIN ( SELECT MAX(rhtxn.ClientHiringManagerID) as ClientHiringManagerID,RequirementID 
				FROM RequirementHiringManagerTxn  rhTxn WITH(NOLOCK) 
				GROUP By RequirementID				
			)hiring on hiring.RequirementID=rm.RequirementID
			left join ClientHiringManagerMaster chms with(nolock)
				on chms.ClientHiringManagerID=hiring.ClientHiringManagerID
				INNER JOIN CountryMaster COUNTRY WITH(NOLOCK)
					ON COUNTRY.CountryID = RM.CountryID
					--Added By Shailesh Desai On 19 May 2023				
				LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK) ON CET.CandidateID = S.CandidateID
				LEFT JOIN EthnicityMaster EM WITH(NOLOCK) ON EM.EthnicityID = CET.EthnicityID				
				LEFT JOIN CandidateDisabilityTxn CDT WITH(NOLOCK) ON CDT.CandidateID = S.CandidateID
				LEFT JOIN DisabilityMaster DM WITH(NOLOCK) ON DM.DisabilityID = CDT.DisabilityID
				LEFT JOIN CandidateVeteranServeTxn CVT WITH(NOLOCK) ON CVT.CandidateID = S.CandidateID
				LEFT JOIN VeteranServeMaster VSM WITH(NOLOCK) ON VSM.VeteranServeID = CVT.VeteranServeID
				LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) ON CGT.CandidateID = S.CandidateID
				LEFT JOIN GenderMaster SGM WITH(NOLOCK) ON SGM.GenderID = CGT.GenderID
				LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) ON CRT.CandidateID = S.CandidateID
				LEFT JOIN HumanRaceMaster SHM WITH(NOLOCK) ON SHM.HumanRaceID = CRT.HumanRaceID
				WHERE  ss.CompanyID=@CompanyID 
					AND  CAST( ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
								BETWEEN  CAST(ISNULL(@StartDate, ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) ) AS DATE)
									AND CAST(ISNULL(@EndDate, ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) ) AS DATE)	
					AND OAM.HiringStatusID = 2
					AND SS.ActionID =  7 								
					AND Ms.ActionTaken = 7
					AND CM.ClientID <> @InHouseClientID	
					AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
					AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)
			union all
			SELECT StatusText=3,
				OAM.BillRateFromClient,
				OAM.PayRateToCandidate,
				HSM.HiringStatusText as 'HiringStatus',
				OAM.CreatedDate OAMCDate,
				OAM.ModifiedDate OAMMDate,
				'' EMDate,
				OAM.OfferAcceptedStartDate,
				Ms.ActionTakenDate,
				CM.ClientName,
				RM.RequirementCode,
				RM.RequirementOpenDate,
				HiringManager=Isnull(chms.ClientHiringManagerName,'Pending')
				,HiringManagerEmail=chms.Email
				,HiringManagerPhone=stuff(stuff(chms.Phone, 4, 0, '-'), 8, 0, '-')	
				,JTM.JobTitleText,				
				RecruiterName = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
							INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
							WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3),
				ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,
				CC.CandidateID,
				RM.RequirementID,
				ACname.DisplayUserName as 'AccountManager',
				SDMname.DisplayUserName as 'ServiceDeliveryManager',
				DSDname.DisplayUserName as 'DirectorServiceDelivery',
				CatM.CategoryName as RequirementCategory,-- Added by Nehal for Export
				ExemptOT = (SELECT TOP 1 ExemptOverTimeRate 
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID) -- Added by Nehal for Exempt OT
				,ExemptStatus = ISNULL((SELECT TOP 1  CASE WHEN IsExempt = 1 THEN 'Exempt' ELSE 'Non-exempt' END
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID),'--') -- Added by Shailesh for Exempt Status
				,ISNULL(PNM.PortalNameText,'--') AS PortalNameText
				,ISNULL(SGM.GenderText,gm.GenderText) AS GenderText
				,ISNULL(SHM.HumanRaceText,hrm.HumanRaceText) AS HumanRaceText
				,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
				,enddate.EmploymentEndDate
				,OAM.Comment AS NotHiredComment
				,AD.StateName AS Worklocationstate
				,CAD.StateName AS Residencestate
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(18,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(18,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
				,RCD.RequirementClientCategory AS ClientCategory
				,NULL AS Is401KEnrolled
				,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CC.CandidateID and f.FlagID = 19),'-')
				,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CC.CandidateID),'-')
				,IsVeteran =  CAST(CASE WHEN EXISTS(
				Select 1 from CandidatePortal CPP WITH(NOLOCK) Where CPP.PortalNameID in (11,12,17) and CPP.CandidateID = CC.CandidateID)
				    THEN 1 
				    WHEN EXISTS(
				Select 1 from CandidateFlag CPF WITH(NOLOCK)  
				    Where CPF.FlagID in (19) and CPF.CandidateID = CC.CandidateID) THEN 1 
				    ELSE 0 END as BIT ) 		,
				    RM.JobTypeID as JobTypeID	
					,COUNTRY.CountryName AS [Country] 
					,EM.EthnicityText
				,DM.DisabilityText
				,VSM.VeteranServeText
			from  OfferAcceptedMaster OAM WITH(NOLOCK)	
				INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
					ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
				INNER JOIN MultipleSelection MS WITH(NOLOCK)
					ON MS.MultipleSelectionID=OAT.MultipleSelectionID
				INNER JOIN Selection S WITH(NOLOCK)
					ON S.SelectionID=MS.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.RequirementID=S.RequirementID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
					ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN ClientMaster CM WITH(NOLOCK)
					ON CM.ClientID=RM.ClientID
				INNER JOIN CategoryMaster CatM WITH (NOLOCK)
					ON CatM.CategoryID = RM.CategoryID
				INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)
					ON RUT.RequirementID=RM.RequirementID
				LEFT OUTER JOIN UserMaster RCName WITH(NOLOCK)
					ON RCName.UserID=RUT.ResourceCoordinator
				LEFT OUTER JOIN UserMaster ACname WITH(NOLOCK)
					ON ACname.UserID=RUT.AccountManager
				LEFT OUTER JOIN UserMaster SDMname WITH(NOLOCK)
					ON SDMname.UserID=RUT.SDMID
				LEFT OUTER JOIN UserMaster DSDname WITH(NOLOCK)
					ON DSDname.UserID=RUT.DSDID
				INNER JOIN CandidateMaster CC WITH(NOLOCK)
					ON CC.CandidateID=S.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK)
					ON SS.SelectionID=S.SelectionID
				INNER JOIN ActionMaster AM WITH(NOLOCK)
					ON AM.ActionID=SS.ActionID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)
					ON HSM.HiringStatusID=OAM.HiringStatusID
				LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)
					ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK)
					ON CP.CandidateID=CC.CandidateID
				LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK)
					ON PNM.PortalNameID=CP.PortalNameID
				LEFT JOIN Employment E WITH (NOLOCK) 
					ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT JOIN GenderMaster GM WITH (NOLOCK)
					ON GM.GenderID=E.GenderID
				LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK)
					ON HRM.HumanRaceID=E.HumanRaceID
				LEFT OUTER JOIN (
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							FROM EmploymentEnd)enddate 
						ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
				LEFT JOIN RequirementLocation RL WITH (NOLOCK)
					ON RL.RequirementID = RM.RequirementID
				LEFT JOIN vw_AddressDetail AD WITH (NOLOCK) 
					ON AD.AddressID = RL.AddressID
				LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK)
					ON CCT.CandidateID =CC.CandidateID
				LEFT JOIN vw_AddressDetail CAD WITH (NOLOCK)
					ON CAD.AddressID = CCT.AddressID
				LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK)
					ON RCD.RequirementID = RM.RequirementID
				LEFT JOIN ( SELECT MAX(rhtxn.ClientHiringManagerID) as ClientHiringManagerID,RequirementID 
				FROM RequirementHiringManagerTxn  rhTxn WITH(NOLOCK) 
				GROUP By RequirementID				
			)hiring on hiring.RequirementID=rm.RequirementID
			left join ClientHiringManagerMaster chms with(nolock)
				on chms.ClientHiringManagerID=hiring.ClientHiringManagerID
				INNER JOIN CountryMaster COUNTRY WITH(NOLOCK)
					ON COUNTRY.CountryID = RM.CountryID
					--Added By Shailesh Desai On 19 May 2023				
				LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK) ON CET.CandidateID = S.CandidateID
				LEFT JOIN EthnicityMaster EM WITH(NOLOCK) ON EM.EthnicityID = CET.EthnicityID				
				LEFT JOIN CandidateDisabilityTxn CDT WITH(NOLOCK) ON CDT.CandidateID = S.CandidateID
				LEFT JOIN DisabilityMaster DM WITH(NOLOCK) ON DM.DisabilityID = CDT.DisabilityID
				LEFT JOIN CandidateVeteranServeTxn CVT WITH(NOLOCK) ON CVT.CandidateID = S.CandidateID
				LEFT JOIN VeteranServeMaster VSM WITH(NOLOCK) ON VSM.VeteranServeID = CVT.VeteranServeID
				LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) ON CGT.CandidateID = S.CandidateID
				LEFT JOIN GenderMaster SGM WITH(NOLOCK) ON SGM.GenderID = CGT.GenderID
				LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) ON CRT.CandidateID = S.CandidateID
				LEFT JOIN HumanRaceMaster SHM WITH(NOLOCK) ON SHM.HumanRaceID = CRT.HumanRaceID
				WHERE  ss.CompanyID=@CompanyID 
					AND ( CAST( ISNULL(oam.ModifiedDate,oam.CreatedDate)  AS DATE) 
					BETWEEN  CAST(ISNULL(@StartDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)
						AND CAST(ISNULL(@EndDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)	
					AND OAM.HiringStatusID = 3)
					AND SS.ActionID =  7 								
					AND Ms.ActionTaken = 7
					AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
					   AND CM.ClientID <> @InHouseClientID	
					AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)
				     
		union all
			SELECT  StatusText=4,
				OAM.BillRateFromClient,
				OAM.PayRateToCandidate,
				ems.EmploymentProjectStatusText as 'HiringStatus' ,
				OAM.CreatedDate OAMCDate,
				OAM.ModifiedDate OAMMDate,
				E.ModifiedDate EMDate,
				OAM.OfferAcceptedStartDate,
				Ms.ActionTakenDate,
				CLI.ClientName,
				RM.RequirementCode,
				RM.RequirementOpenDate,
				HiringManager=Isnull(chms.ClientHiringManagerName,'Pending')
				,HiringManagerEmail=chms.Email
				,HiringManagerPhone=stuff(stuff(chms.Phone, 4, 0, '-'), 8, 0, '-')	
				,JTM.JobTitleText,
				--RCname.DisplayUserName as RecruiterName,
				RecruiterName = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
							INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
							WHERE Mss.SelectionID= SS.SelectionID and mss.ActionTaken = 3),
				ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,
				CM.CandidateID,
				RM.RequirementID,
				AM.DisplayUserName as 'AccountManager',
				SDMname.DisplayUserName as 'ServiceDeliveryManager',
				DSDname.DisplayUserName as 'DirectorServiceDelivery',
				CatM.CategoryName as RequirementCategory,-- Added by Nehal for Export
				ExemptOT = (SELECT TOP 1 ExemptOverTimeRate 
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = eOTxn.EmploymentOATXNID) -- Added by Nehal for Exempt OT
				,ExemptStatus = ISNULL((SELECT TOP 1  CASE WHEN IsExempt = 1 THEN 'Exempt' ELSE 'Non-exempt' END
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = eOTxn.EmploymentOATXNID),'--') -- Added by Shailesh for Exempt Status
				,ISNULL(PNM.PortalNameText,'--') AS PortalNameText
				,ISNULL(SGM.GenderText,gm.GenderText) AS GenderText
				,ISNULL(SHM.HumanRaceText,hrm.HumanRaceText) AS HumanRaceText
				,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
				,enddate.EmploymentEndDate
				,OAM.Comment AS NotHiredComment
				,AD.StateName AS Worklocationstate
				,CAD.StateName AS Residencestate
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(18,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
				,(Convert(decimal(18,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(18,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
				,RCD.RequirementClientCategory AS ClientCategory
				,Is401KEnrolled = (SELECT FlagID FROM CandidateFlag CF WITH(NOLOCK) WHERE CF.FlagID = 6 AND CF.CandidateID = CM.CandidateID)  ---------- Eligible for 401K -------
				,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CM.CandidateID and f.FlagID = 19),'-')
				,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CM.CandidateID),'-')
				,IsVeteran =  CAST(CASE WHEN EXISTS(
				Select 1 from CandidatePortal CPP WITH(NOLOCK) Where CPP.PortalNameID in (11,12,17) and CPP.CandidateID = CM.CandidateID)
				    THEN 1 
				    WHEN EXISTS(
				Select 1 from CandidateFlag CPF WITH(NOLOCK)  
				    Where CPF.FlagID in (19) and CPF.CandidateID = CM.CandidateID) THEN 1 
				    ELSE 0 END as BIT ) 	,
				    RM.JobTypeID as JobTypeID
					,COUNTRY.CountryName AS [Country] 
					,EM.EthnicityText
				,DM.DisabilityText
				,VSM.VeteranServeText
			FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
				INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
					ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) 
					ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
						AND MS.ActionTaken=7
				INNER JOIN Selection SS WITH(NOLOCK)
					ON SS.SelectionID=MS.SelectionID
				INNER JOIN SingleSelection SLS WITH(NOLOCK)	
					ON SLS.SelectionID=SS.SelectionID
				INNER JOIN ActionMaster ATM WITH (NOLOCK) 
					ON SLS.ActionID = ATM.ActionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK)
					ON CM.CandidateID=SS.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.RequirementID=SS.RequirementID
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) 
					ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN CategoryMaster CatM WITH (NOLOCK) on CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)		
					on OAM.OfferAcceptedID = oTxn.OfferAcceptedID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)	
					on HSM.HiringStatusID=OAM.HiringStatusID

				INNER JOIN ClientMaster CLI WITH(NOLOCK)
					ON CLI.ClientID=RM.ClientID
				LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)
					ON RVM.RequirementID=RM.RequirementID
				LEFT JOIN CandidateContactTxn CCT WITH(NOLOCK)
					ON CCT.CandidateID=cm.CandidateID
				LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
					ON RUT.RequirementID=RM.RequirementID
				LEFT OUTER JOIN UserMaster AM WITH (NOLOCK)
					ON AM.UserID=RUT.AccountManager
				LEFT OUTER JOIN UserMaster SDMname WITH(NOLOCK)
					ON SDMname.UserID=RUT.SDMID
				LEFT OUTER JOIN UserMaster DSDname WITH(NOLOCK)
					ON DSDname.UserID=RUT.DSDID
				LEFT JOIN Employment E WITH (NOLOCK)
					ON eOTxn.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT JOIN GenderMaster GM WITH (NOLOCK)
					ON GM.GenderID=E.GenderID
				LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK)
					ON HRM.HumanRaceID=E.HumanRaceID
				LEFT OUTER JOIN (
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							FROM EmploymentEnd)enddate 
						ON enddate.EmploymentOATXNID = eOTxn.EmploymentOATXNID and enddate.destrank = 1
				INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
					ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) 
					ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK)
					ON CP.CandidateID=CM.CandidateID
				LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK) 
					ON PNM.PortalNameID=CP.PortalNameID
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
					ON RL.RequirementID = RM.RequirementID
				LEFT JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) 
					ON AD.AddressID = RL.AddressID						
				LEFT JOIN Beta_vw_AddressDetail CAD WITH (NOLOCK)
					ON CAD.AddressID = CCT.AddressID
				LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) 
					ON RCD.RequirementID = RM.RequirementID
				LEFT JOIN ( SELECT MAX(rhtxn.ClientHiringManagerID) as ClientHiringManagerID,RequirementID 
				FROM RequirementHiringManagerTxn  rhTxn WITH(NOLOCK) 
				GROUP By RequirementID				
			)hiring on hiring.RequirementID=rm.RequirementID
			left join ClientHiringManagerMaster chms with(nolock)
				on chms.ClientHiringManagerID=hiring.ClientHiringManagerID
				INNER JOIN CountryMaster COUNTRY WITH(NOLOCK)
					ON COUNTRY.CountryID = RM.CountryID
					--Added By Shailesh Desai On 19 May 2023				
				LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK) ON CET.CandidateID = SS.CandidateID
				LEFT JOIN EthnicityMaster EM WITH(NOLOCK) ON EM.EthnicityID = CET.EthnicityID				
				LEFT JOIN CandidateDisabilityTxn CDT WITH(NOLOCK) ON CDT.CandidateID = SS.CandidateID
				LEFT JOIN DisabilityMaster DM WITH(NOLOCK) ON DM.DisabilityID = CDT.DisabilityID
				LEFT JOIN CandidateVeteranServeTxn CVT WITH(NOLOCK) ON CVT.CandidateID = SS.CandidateID
				LEFT JOIN VeteranServeMaster VSM WITH(NOLOCK) ON VSM.VeteranServeID = CVT.VeteranServeID
				LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) ON CGT.CandidateID = SS.CandidateID
				LEFT JOIN GenderMaster SGM WITH(NOLOCK) ON SGM.GenderID = CGT.GenderID
				LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) ON CRT.CandidateID = SS.CandidateID
				LEFT JOIN HumanRaceMaster SHM WITH(NOLOCK) ON SHM.HumanRaceID = CRT.HumanRaceID
				WHERE  ss.CompanyID=@CompanyID 
					AND  EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
					AND CAST( ISNULL(enddate.EmploymentEndDate, E.ModifiedDate)  AS DATE) 
						BETWEEN  CAST(ISNULL(@StartDate, ISNULL(enddate.EmploymentEndDate, E.ModifiedDate) ) AS DATE)
					AND CAST(ISNULL(@EndDate, ISNULL(enddate.EmploymentEndDate, E.ModifiedDate) ) AS DATE)			
				AND CLI.ClientID <> @InHouseClientID
				AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
				AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)
			END
		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END
	
	
	
END

GO

