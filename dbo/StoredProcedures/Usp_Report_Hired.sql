

CREATE PROCEDURE  [Usp_Report_Hired] 
/*
	Author		:	Haresh Kyada
	Update date	:	19-Oct-2016
	Description	:	Get Hired Candidate list details...................
 	Parameters	:	Exec [Usp_Report_Hired]   1,500,2,N'2015-07-01',N'2016-07-30'
 	
 	Exec [Usp_Report_Hired]   1, 50,2,N'2019-01-01',N'2019-12-31'
 	
*/
--Declare
	 @PageNo INT = 1
	,@PageSize INT = 10
	,@FilterBy INT = 0 ---------- Filter By 1 = In Progress, 2 = Hired, 3 = Not Hired, 4 = Concluded
	,@StartDate DATETIME = NULL -- '2016-01-01 00:00:00.000'
	,@EndDate DATETIME = NULL -- '2016-12-01 00:00:00.000'
AS       
BEGIN          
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
		
		declare @cnt int = 1, @firstRecord int	
		SET @firstRecord = (@pageNo - 1) * @pageSize  
		
			 
		Exec [Usp_Report_HiredCandidateCount]  @StartDate,@EndDate	
 
		
		if(@FilterBy=0)
			begin
				Exec [Usp_Report_HiredCandidateExport]   @StartDate,@EndDate
			end
		
		else IF @FilterBy = 1  -----(1 = In Progress)
			BEGIN	 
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
					ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),CC.Email)AS CandidateName,
					CC.CandidateID,
					RM.RequirementID,
					ACname.DisplayUserName as 'AccountManager',
					CatM.CategoryName as RequirementCategory-- Added by Nehal for Export					
					,gm.GenderText
					,hrm.HumanRaceText
					,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
					,enddate.EmploymentEndDate	
					,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
					,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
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
						LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
						LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID
						LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID=E.HumanRaceID
						LEFT OUTER JOIN (
								SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
									ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
									FROM EmploymentEnd)enddate 
								ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1						
						WHERE ( CAST( OAM.CreatedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
											AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)	AND OAM.HiringStatusID = 1)
							AND EPSD.EmploymentProjectStatusMasterID is null
							AND SS.ActionID =  7 								
							AND Ms.ActionTaken = 7 and cm.ClientID<>110
						ORDER BY OAM.CreatedDate
						
				END
			ELSE IF @FilterBy = 2  -----(2 = Hired)
				BEGIN		
					SELECT 
						StatusText=2,
						OAM.BillRateFromClient,
						OAM.PayRateToCandidate,
						CASE WHEN EPSM.EmploymentProjectStatusText = 'Current' THEN 'Hired' ELSE EPSM.EmploymentProjectStatusText END as 'HiringStatus',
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
						ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),CC.Email)AS CandidateName,
						CC.CandidateID,
						RM.RequirementID,
						ACname.DisplayUserName as 'AccountManager',
						CatM.CategoryName as RequirementCategory, -- Added by Nehal for Export
						ExemptOT = (SELECT TOP 1 ExemptOverTimeRate 
								FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID) -- Added by Nehal for Exempt OT
						,ExemptStatus = ISNULL((SELECT TOP 1  CASE WHEN IsExempt = 1 THEN 'Exempt' ELSE 'Non-exempt' END
								FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID),'--') -- Added by Shailesh for Exempt Status
						 ,gm.GenderText
						 ,hrm.HumanRaceText
						 ,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
						 ,enddate.EmploymentEndDate
						 ,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
						,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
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
							LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
							LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID							
							LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID
							LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID=E.HumanRaceID
							LEFT OUTER JOIN (
								SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
									ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
									FROM EmploymentEnd)enddate 
								ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
							WHERE 
								(CAST( isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
											BETWEEN  CAST(ISNULL(@StartDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
												AND CAST(ISNULL(@EndDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)	AND OAM.HiringStatusID = 2)
								AND SS.ActionID =  7 								
								AND Ms.ActionTaken = 7
								and cm.ClientID<>110
						ORDER BY E.EmploymentStartDate
						
				END
			ELSE IF @FilterBy = 3  -----(3 = Not Hired)
				BEGIN	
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
					ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),CC.Email)AS CandidateName,
					CC.CandidateID,
					RM.RequirementID,
					ACname.DisplayUserName as 'AccountManager',
					CatM.CategoryName as RequirementCategory-- Added by Nehal for Export
					,gm.GenderText
					,hrm.HumanRaceText
					,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
					,enddate.EmploymentEndDate
					,OAM.Comment AS NotHiredComment
					,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
					,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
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
						left JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
						LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
						LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID							
						LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID
						LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID=E.HumanRaceID
						LEFT OUTER JOIN (
								SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
									ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
									FROM EmploymentEnd)enddate 
								ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
						
						WHERE ( CAST( ISNULL(oam.ModifiedDate,oam.CreatedDate)  AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)
											AND CAST(ISNULL(@EndDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)	
							AND OAM.HiringStatusID = 3)
							AND SS.ActionID =  7 								
							AND Ms.ActionTaken = 7 and cm.ClientID<>110
						ORDER BY OAM.ModifiedDate
						
				END
			ELSE IF @FilterBy = 4  -----(4 = Concluded)
				BEGIN	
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
					,gm.GenderText
					,hrm.HumanRaceText
					,EmploymentStartDate=ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)
					,enddate.EmploymentEndDate
					,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(OAM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
					,(Convert(decimal(8,2),(isnull(OAM.BillRateFromClient, 0) - isnull(OAM.PayRateToCandidate, 0)) / Case WHEN CAST(OAM.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(OAM.BillRateFromClient, 1) END)) * 100 AS GrossMargin				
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
						LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)
							ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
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
					WHERE EPSD.EmploymentProjectStatusMasterID not in (1,10,11)
					 AND CAST( ISNULL(enddate.EmploymentEndDate, E.ModifiedDate) AS DATE) 
										BETWEEN  CAST(ISNULL(@StartDate, ISNULL(enddate.EmploymentEndDate, E.ModifiedDate) ) AS DATE)
											AND CAST(ISNULL(@EndDate, ISNULL(enddate.EmploymentEndDate, E.ModifiedDate) ) AS DATE)			
						AND CLI.ClientID <> 110
					ORDER BY enddate.EmploymentEndDate 
						
				END
		
		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END
	
	
	
END

GO

