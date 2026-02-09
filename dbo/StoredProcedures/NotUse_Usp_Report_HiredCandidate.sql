

CREATE PROCEDURE [NotUse_Usp_Report_HiredCandidate] 
/*
	Author		:	Haresh 
	Update date	:	28-Aug-2014
	Description	:	Get Hired Candidate list details...................
 	Parameters	:	Exec [Usp_Report_HiredCandidate]   1,50,0,45,5,0,N'2015-07-01',N'2015-08-30'
 	
 	Exec [Usp_Report_HiredCandidate]   1, 50,0,45,5,0,N'2016-01-01',N'2016-01-31'
 	
*/
--Declare
	 @PageNo INT = 1
	,@PageSize INT = 10
	,@FilterBy INT = 0
	,@UserID INT = NULL
	,@ClientID INT = NULL
	,@ActionID INT = NULL
	,@StartDate DATETIME = NULL -- '2016-01-01 00:00:00.000'
	,@EndDate DATETIME = NULL -- '2016-12-01 00:00:00.000'
	  
AS       
BEGIN          
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		set @ActionID=7
		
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
		
			 
			
;WITH CTS AS (		 
			select 
					OAM.BillRateFromClient,
					OAM.PayRateToCandidate,
					HSM.HiringStatusText 'HiringStatus',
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
					CatM.CategoryName as RequirementCategory-- Added by Nehal for Export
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
						WHERE (
								(
									(CAST( OAM.CreatedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
											AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)	AND OAM.HiringStatusID = 1)
											AND EPSD.EmploymentProjectStatusMasterID is null
									OR 
									(
										(CAST( OAM.CreatedDate AS DATE) 
										BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
												AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)	AND OAM.HiringStatusID = 2)
											AND EPSD.EmploymentProjectStatusMasterID in (1)
											)
								) 
								OR 
								(CAST( OAM.ModifiedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, OAM.ModifiedDate) AS DATE)
											AND CAST(ISNULL(@EndDate, OAM.ModifiedDate) AS DATE) AND OAM.HiringStatusID = 3	)	
												)
							AND SS.ActionID =  @ActionID 								
							AND Ms.ActionTaken = @ActionID 	
							
				UNION ALL
							
				select 
					OAM.BillRateFromClient,
					OAM.PayRateToCandidate,
					'Project Started' as 'HiringStatus',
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
					CatM.CategoryName as RequirementCategory-- Added by Nehal for Export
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
						INNER JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
						LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						WHERE 
							(CAST( E.EmploymentStartDate AS DATE) 
										BETWEEN  CAST(ISNULL(@StartDate, E.EmploymentStartDate) AS DATE)
											AND CAST(ISNULL(@EndDate, E.EmploymentStartDate) AS DATE)	AND OAM.HiringStatusID = 2)
							AND EPSD.EmploymentProjectStatusMasterID in (1)
							AND SS.ActionID =  @ActionID 								
							AND Ms.ActionTaken = @ActionID 		 
							

				Union ALL

				SELECT  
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
					CatM.CategoryName as RequirementCategory-- Added by Nehal for Export
					 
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
						INNER JOIN Employment E WITH(NOLOCK)
							ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
						LEFT OUTER JOIN (			
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
								FROM EmploymentEnd  WITH(NOLOCK)
						) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
						INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
							ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
						LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) 
							ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
					WHERE EPSD.EmploymentProjectStatusMasterID not in (1)
					 AND CAST( enddate.EEDate AS DATE) 
										BETWEEN  CAST(ISNULL(@StartDate, enddate.EEDate) AS DATE)
											AND CAST(ISNULL(@EndDate, enddate.EEDate) AS DATE)			
						AND CLI.ClientID <> 110
						

				) 
				,
				CTSS as (Select  ROW_NUMBER()  OVER(PARTITION BY   CandidateID Order by HiringStatus DESC, CandidateID ) RNo, * from CTS)
				Select BillRateFromClient,
					PayRateToCandidate,
					HiringStatus ,
					OAMCDate,
					OAMMDate,
					EMDate,
					OfferAcceptedStartDate,
					ActionTakenDate,
					ClientName,
					RequirementCode,
					RequirementOpenDate,
					ClientHiringManagerName
					JobTitleText,
					RecruiterName,
					CandidateName,
					CandidateID,
					RequirementID,
					AccountManager,
					RequirementCategory
					,COUNT(0) OVER() AS TotalCount  
					 FROM CTSS WHERE RNo = 1 
				ORDER BY CTSS.OfferAcceptedStartDate	 
			 	 

		
		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END

GO

