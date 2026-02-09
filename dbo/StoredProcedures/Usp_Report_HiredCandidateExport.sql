






CREATE PROCEDURE  [Usp_Report_HiredCandidateExport] 
/*
	Author		:	Sandip Patel 
	Update date	:	19-Oct-2016
	Description	:	Get Hired Candidate list details for generating a excel file (Means Export to Excel File)...................
 				4 Table Output ( 1 = In Progress, 2 = Hired, 3 = Not Hired, 4 = Concluded )
	Parameters	:	Exec [Usp_Report_HiredCandidate]   1,50,1,N'2019-01-01',N'2019-07-30'
 	
 	Exec [Usp_Report_HiredCandidateExport]    N'2019-01-01',N'2019-08-31'
 	
*/
--Declare
	@StartDate DATETIME = NULL -- '2016-01-01 00:00:00.000'
	,@EndDate DATETIME = NULL -- '2016-12-01 00:00:00.000'
AS       
BEGIN          
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		
		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			END
			
		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE();
			END
		

		------(1 = In Progress)
				SELECT 
					StatusText=1,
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
					ClientHiringManagerName
						 = ( SELECT TOP 1 ClientHiringManagerName 
									FROM RequirementHiringManagerTxn RHMT WITH(NOLOCK) 
									LEFT OUTER JOIN ClientHiringManagerMaster CHMM WITH(NOLOCK) 
											ON RHMT.ClientHiringManagerID=CHMM.ClientHiringManagerID
								Where RM.RequirementID=RHMT.RequirementID									
						 ),
					JTM.JobTitleText,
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
					,AD.StateName AS Worklocationstate
					,CAD.StateName AS Residencestate
					,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
					,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
					,RCD.RequirementClientCategory AS ClientCategory
					,NULL AS Is401KEnrolled
					,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CC.CandidateID and f.FlagID = 19),'-')
					,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CC.CandidateID),'-')
					 from  OfferAcceptedMaster OAM WITH(NOLOCK)	
						inner join OfferAcceptedTXN OAT WITH(NOLOCK)		on OAM.OfferAcceptedID=OAT.OfferAcceptedID
						inner join MultipleSelection MS WITH(NOLOCK)		on MS.MultipleSelectionID=OAT.MultipleSelectionID
						inner join Selection S WITH(NOLOCK)					on S.SelectionID=MS.SelectionID
						inner join RequirementMaster RM WITH(NOLOCK)		on RM.RequirementID=S.RequirementID
						inner join JobTitleMaster JTM WITH(NOLOCK)			on JTM.JobTitleID=RM.JobTitleID
						inner join ClientMaster CM WITH(NOLOCK)				on CM.ClientID=RM.ClientID
						INNER JOIN CategoryMaster CatM WITH (NOLOCK)		on CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export
						inner join RequirementUserTxn RUT WITH(NOLOCK)		on RUT.RequirementID=RM.RequirementID
						left outer join UserMaster RCName WITH(NOLOCK)		on RCName.UserID=RUT.ResourceCoordinator
						left outer join UserMaster ACname WITH(NOLOCK)		on ACname.UserID=RUT.AccountManager
						inner join CandidateMaster CC WITH(NOLOCK)			on CC.CandidateID=S.CandidateID
						inner join SingleSelection SS WITH(NOLOCK)			on SS.SelectionID=S.SelectionID
						inner join ActionMaster AM WITH(NOLOCK)				on AM.ActionID=SS.ActionID
						inner join HiringStatusMaster HSM WITH(NOLOCK)				on HSM.HiringStatusID=OAM.HiringStatusID
						LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
						LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID=CC.CandidateID
						LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK) ON PNM.PortalNameID=CP.PortalNameID
						LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
						LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID
						LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID=E.HumanRaceID
						LEFT OUTER JOIN (
								SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
									ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
									FROM EmploymentEnd)enddate 
								ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
						Left Join RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
						Left Join vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID
						Left Join CandidateContactTxn CCT WITH (NOLOCK) ON CCT.CandidateID =CC.CandidateID
						Left Join vw_AddressDetail CAD WITH (NOLOCK) ON CAD.AddressID = CCT.AddressID
						LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) ON RCD.RequirementID = RM.RequirementID

						WHERE ( CAST( OAM.CreatedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
											AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)	AND OAM.HiringStatusID = 1)
							---AND EPSD.EmploymentProjectStatusMasterID is null
							AND SS.ActionID =  7 								
							AND Ms.ActionTaken = 7
		------(2 = Hired)
				union all
				SELECT 
					StatusText=2,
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
						ClientHiringManagerName
							 = ( SELECT TOP 1 ClientHiringManagerName 
										FROM RequirementHiringManagerTxn RHMT WITH(NOLOCK) 
										LEFT OUTER JOIN ClientHiringManagerMaster CHMM WITH(NOLOCK) 
												ON RHMT.ClientHiringManagerID=CHMM.ClientHiringManagerID
									Where RM.RequirementID=RHMT.RequirementID									
							 ),
						JTM.JobTitleText,
						--RCname.DisplayUserName as RecruiterName,
						RecruiterName = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
									INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
									WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3),
						ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,
						CC.CandidateID,
						RM.RequirementID,
						ACname.DisplayUserName as 'AccountManager',
						CatM.CategoryName as RequirementCategory, -- Added by Nehal for Export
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
						,AD.StateName AS Worklocationstate
						,CAD.StateName AS Residencestate
						,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
						,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
						,RCD.RequirementClientCategory AS ClientCategory
						,Is401KEnrolled = (SELECT FlagID FROM CandidateFlag CF WITH(NOLOCK) WHERE CF.FlagID = 6 AND CF.CandidateID = CC.CandidateID)  ---------- Eligible for 401K -------
						,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CC.CandidateID and f.FlagID = 19),'-')
						,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CC.CandidateID),'-')
						from  OfferAcceptedMaster OAM WITH(NOLOCK)	
							inner join OfferAcceptedTXN OAT WITH(NOLOCK)		on OAM.OfferAcceptedID=OAT.OfferAcceptedID
							inner join MultipleSelection MS WITH(NOLOCK)		on MS.MultipleSelectionID=OAT.MultipleSelectionID
							inner join Selection S WITH(NOLOCK)					on S.SelectionID=MS.SelectionID
							inner join RequirementMaster RM WITH(NOLOCK)		on RM.RequirementID=S.RequirementID
							inner join JobTitleMaster JTM WITH(NOLOCK)			on JTM.JobTitleID=RM.JobTitleID
							inner join ClientMaster CM WITH(NOLOCK)				on CM.ClientID=RM.ClientID
							INNER JOIN CategoryMaster CatM WITH (NOLOCK)		on CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export
							inner join RequirementUserTxn RUT WITH(NOLOCK)		on RUT.RequirementID=RM.RequirementID
							left outer join UserMaster RCName WITH(NOLOCK)		on RCName.UserID=RUT.ResourceCoordinator
							left outer join UserMaster ACname WITH(NOLOCK)		on ACname.UserID=RUT.AccountManager
							inner join CandidateMaster CC WITH(NOLOCK)			on CC.CandidateID=S.CandidateID
							inner join SingleSelection SS WITH(NOLOCK)			on SS.SelectionID=S.SelectionID
							inner join ActionMaster AM WITH(NOLOCK)				on AM.ActionID=SS.ActionID
							inner join HiringStatusMaster HSM WITH(NOLOCK)				on HSM.HiringStatusID=OAM.HiringStatusID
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
							Left Join RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
							Left Join vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID
							Left Join CandidateContactTxn CCT WITH (NOLOCK) ON CCT.CandidateID =CC.CandidateID
							Left Join vw_AddressDetail CAD WITH (NOLOCK) ON CAD.AddressID = CCT.AddressID
							LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) ON RCD.RequirementID = RM.RequirementID
							WHERE CAST( ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
											BETWEEN  CAST(ISNULL(@StartDate, ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) ) AS DATE)
												AND CAST(ISNULL(@EndDate, ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) ) AS DATE)	
								AND OAM.HiringStatusID = 2
								AND SS.ActionID =  7 								
								AND Ms.ActionTaken = 7
								AND CM.ClientID <> 110	
		------(3 = Not Hired)
				union all
				SELECT 
					StatusText=3,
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
					ClientHiringManagerName
						 = ( SELECT TOP 1 ClientHiringManagerName 
									FROM RequirementHiringManagerTxn RHMT WITH(NOLOCK) 
									LEFT OUTER JOIN ClientHiringManagerMaster CHMM WITH(NOLOCK) 
											ON RHMT.ClientHiringManagerID=CHMM.ClientHiringManagerID
								Where RM.RequirementID=RHMT.RequirementID									
						 ),
					JTM.JobTitleText,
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
					,AD.StateName AS Worklocationstate
					,CAD.StateName AS Residencestate
					,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
					,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
					,RCD.RequirementClientCategory AS ClientCategory
					,NULL AS Is401KEnrolled
					,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CC.CandidateID and f.FlagID = 19),'-')
					,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CC.CandidateID),'-')
					 from  OfferAcceptedMaster OAM WITH(NOLOCK)	
						inner join OfferAcceptedTXN OAT WITH(NOLOCK)		on OAM.OfferAcceptedID=OAT.OfferAcceptedID
						inner join MultipleSelection MS WITH(NOLOCK)		on MS.MultipleSelectionID=OAT.MultipleSelectionID
						inner join Selection S WITH(NOLOCK)					on S.SelectionID=MS.SelectionID
						inner join RequirementMaster RM WITH(NOLOCK)		on RM.RequirementID=S.RequirementID
						inner join JobTitleMaster JTM WITH(NOLOCK)			on JTM.JobTitleID=RM.JobTitleID
						inner join ClientMaster CM WITH(NOLOCK)				on CM.ClientID=RM.ClientID
						INNER JOIN CategoryMaster CatM WITH (NOLOCK)		on CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export
						inner join RequirementUserTxn RUT WITH(NOLOCK)		on RUT.RequirementID=RM.RequirementID
						left outer join UserMaster RCName WITH(NOLOCK)		on RCName.UserID=RUT.ResourceCoordinator
						left outer join UserMaster ACname WITH(NOLOCK)		on ACname.UserID=RUT.AccountManager
						inner join CandidateMaster CC WITH(NOLOCK)			on CC.CandidateID=S.CandidateID
						inner join SingleSelection SS WITH(NOLOCK)			on SS.SelectionID=S.SelectionID
						inner join ActionMaster AM WITH(NOLOCK)				on AM.ActionID=SS.ActionID
						inner join HiringStatusMaster HSM WITH(NOLOCK)				on HSM.HiringStatusID=OAM.HiringStatusID
						LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
						LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID=CC.CandidateID
						LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK) ON PNM.PortalNameID=CP.PortalNameID
						LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
						LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID
						LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID=E.HumanRaceID
						LEFT OUTER JOIN (
								SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
									ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
									FROM EmploymentEnd)enddate 
								ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
						Left Join RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
						Left Join vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID
						Left Join CandidateContactTxn CCT WITH (NOLOCK) ON CCT.CandidateID =CC.CandidateID
						Left Join vw_AddressDetail CAD WITH (NOLOCK) ON CAD.AddressID = CCT.AddressID
						LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) ON RCD.RequirementID = RM.RequirementID
						WHERE ( CAST( ISNULL(oam.ModifiedDate,oam.CreatedDate)  AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)
											AND CAST(ISNULL(@EndDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)	
							AND OAM.HiringStatusID = 3)
							AND SS.ActionID =  7 								
							AND Ms.ActionTaken = 7
		------(4 = Concluded)
				union all
				SELECT  
					StatusText=4,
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
					ClientHiringManagerName
						 = ( SELECT TOP 1 ClientHiringManagerName 
									FROM RequirementHiringManagerTxn RHMT WITH(NOLOCK) 
									LEFT OUTER JOIN ClientHiringManagerMaster CHMM WITH(NOLOCK) 
											ON RHMT.ClientHiringManagerID=CHMM.ClientHiringManagerID
								Where RM.RequirementID=RHMT.RequirementID									
						 ),
					JTM.JobTitleText,
					--RCname.DisplayUserName as RecruiterName,
					RecruiterName = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
								INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
								WHERE Mss.SelectionID= SS.SelectionID and mss.ActionTaken = 3),
					ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,
					CM.CandidateID,
					RM.RequirementID,
					AM.DisplayUserName as 'AccountManager',
					CatM.CategoryName as RequirementCategory,-- Added by Nehal for Export
					ExemptOT = (SELECT TOP 1 ExemptOverTimeRate 
								FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = eOTxn.EmploymentOATXNID) -- Added by Nehal for Exempt OT
					,ExemptStatus = ISNULL((SELECT TOP 1  CASE WHEN IsExempt = 1 THEN 'Exempt' ELSE 'Non-exempt' END
								FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = eOTxn.EmploymentOATXNID),'--') -- Added by Shailesh for Exempt Status
					,ISNULL(PNM.PortalNameText,'--') AS PortalNameText
					,gm.GenderText
					,hrm.HumanRaceText
					,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
					,enddate.EmploymentEndDate
					,OAM.Comment AS NotHiredComment
					,AD.StateName AS Worklocationstate
					,CAD.StateName AS Residencestate
					,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
					,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
					,RCD.RequirementClientCategory AS ClientCategory
					,Is401KEnrolled = (SELECT FlagID FROM CandidateFlag CF WITH(NOLOCK) WHERE CF.FlagID = 6 AND CF.CandidateID = CM.CandidateID)  ---------- Eligible for 401K -------
					,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CM.CandidateID and f.FlagID = 19),'-')
					,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CM.CandidateID),'-')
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
							INNER JOIN ActionMaster ATM WITH (NOLOCK) ON 
							SLS.ActionID = ATM.ActionID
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
							ON CCT.CandidateID = CM.CandidateID 
						LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
							ON RUT.RequirementID=RM.RequirementID
						LEFT OUTER JOIN UserMaster AM WITH (NOLOCK)
							ON AM.UserID=RUT.AccountManager
						LEFT JOIN Employment E WITH (NOLOCK) on eOTxn.EmploymentOATXNID = E.EmploymentOATXNID
						LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID
						LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID=E.HumanRaceID
						LEFT OUTER JOIN (
								SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
									ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
									FROM EmploymentEnd)enddate 
								ON enddate.EmploymentOATXNID = eOTxn.EmploymentOATXNID and enddate.destrank = 1
						INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
							ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
						LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) 
							ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
						LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID=CM.CandidateID
						LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK) ON PNM.PortalNameID=CP.PortalNameID
						Left Join RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
						Left Join vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID						
						Left Join vw_AddressDetail CAD WITH (NOLOCK) ON CAD.AddressID = CCT.AddressID
						LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) ON RCD.RequirementID = RM.RequirementID
					WHERE EPSD.EmploymentProjectStatusMasterID not in (1,10,11)
					 AND CAST( ISNULL(enddate.EmploymentEndDate, E.ModifiedDate)  AS DATE) 
										BETWEEN  CAST(ISNULL(@StartDate, ISNULL(enddate.EmploymentEndDate, E.ModifiedDate) ) AS DATE)
											AND CAST(ISNULL(@EndDate, ISNULL(enddate.EmploymentEndDate, E.ModifiedDate) ) AS DATE)			
						AND CLI.ClientID <> 110
		
		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END

GO

