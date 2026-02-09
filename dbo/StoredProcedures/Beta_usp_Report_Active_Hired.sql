CREATE PROCEDURE  [Beta_usp_Report_Active_Hired] 
/*
	Author		:	Haresh Kyada
	date		:	06/09/2021
	Desc		: get the list of conusltants in between date
Declare
*/
	 @PageNo INT = 1
	,@PageSize INT = 10	
	,@StartDate DATETIME = NULL --N'2020-01-01'
	,@EndDate DATETIME = NULL  --N'2020-12-31'
	,@ClientIDs VARCHAR(2000)=NULL
	,@CompanyID TINYINT=1	
AS       
BEGIN          
	BEGIN          
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110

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
				CatM.CategoryName as RequirementCategory,-- Added by Nehal for Export
				ExemptOT = (SELECT TOP 1 ExemptOverTimeRate 
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID) -- Added by Nehal for Exempt OT
				,ExemptStatus = ISNULL((SELECT TOP 1  CASE WHEN IsExempt = 1 THEN 'Exempt' ELSE 'Non-exempt' END
							FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID),'--') -- Added by Shailesh for Exempt Status
				,ISNULL(PNM.PortalNameText,'--') AS PortalNameText
				,gm.GenderText
				,hrm.HumanRaceText
				,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
				,enddate.EmploymentEndDate
				,OAM.Comment AS NotHiredComment
				,AD.StateName AS WorklocationState
				,CAD.StateName AS ResidenceState
				,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
				,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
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
			WHERE ss.CompanyID=@CompanyID 				
				AND SS.ActionID =  7 								
				AND SS.ActionID=7					
				AND HSM.HiringStatusID = 2	
				AND ((  CONVERT(VARCHAR(6),E.EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)
						and CONVERT(VARCHAR(6),EmploymentEndDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12))
						or (CONVERT(VARCHAR(6),E.EmploymentStartDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)
						AND CONVERT(VARCHAR(6),e.EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)
					))
				AND ClientAccountTypeID = 1				
				AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
				AND CM.ClientID <> @InHouseClientID	
			
		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END
	
	
	
END

GO

