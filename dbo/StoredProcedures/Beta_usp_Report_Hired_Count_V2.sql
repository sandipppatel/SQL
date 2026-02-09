


CREATE PROCEDURE  [Beta_usp_Report_Hired_Count_V2] 
/*
	Author		:	Haresh Kyada
	Update date	:	02/07/2020
	Description	:	Get Hired Candidate list count for generating a count of each tab..................
 				Select Line Output for Counting of In Progress,  Hired,  Not Hired and Concluded 	
*/
--Declare
	@StartDate DATETIME = NULL -- '2016-01-01 00:00:00.000'
	,@EndDate DATETIME = NULL -- '2016-12-01 00:00:00.000'
	,@ClientIDs VARCHAR(2000)=NULL
	,@CompanyID TINYINT=NULL
	,@CountryID TINYINT=NULL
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
		DECLARE @IsClient INT=0
		IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')
			BEGIN
				SET	@IsClient = 1;
			END
 

			Select 
				'InProgress' = 
				(SELECT Count(1)  
					 from  OfferAcceptedMaster OAM WITH(NOLOCK)	
						inner join OfferAcceptedTXN OAT WITH(NOLOCK)		on OAM.OfferAcceptedID=OAT.OfferAcceptedID
						inner join MultipleSelection MS WITH(NOLOCK)		on MS.MultipleSelectionID=OAT.MultipleSelectionID
						inner join Selection S WITH(NOLOCK)					on S.SelectionID=MS.SelectionID
						inner join RequirementMaster RM WITH(NOLOCK)		on RM.RequirementID=S.RequirementID
						inner join JobTitleMaster JTM WITH(NOLOCK)			on JTM.JobTitleID=RM.JobTitleID
						inner join ClientMaster CM WITH(NOLOCK)				on CM.ClientID=RM.ClientID
						INNER JOIN CategoryMaster CatM WITH (NOLOCK)		on CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export
						inner join RequirementUserTxn RUT WITH(NOLOCK)		on RUT.RequirementID=RM.RequirementID
						inner join CandidateMaster CC WITH(NOLOCK)			on CC.CandidateID=S.CandidateID
						inner join SingleSelection SS WITH(NOLOCK)			on SS.SelectionID=S.SelectionID
						inner join ActionMaster AM WITH(NOLOCK)				on AM.ActionID=SS.ActionID
						inner join HiringStatusMaster HSM WITH(NOLOCK)		on HSM.HiringStatusID=OAM.HiringStatusID
						inner join CountryMaster COUNTRY WITH(NOLOCK)		on COUNTRY.CountryID = RM.CountryID
						WHERE SS.CompanyID =@CompanyID
							AND ( CAST( OAM.CreatedDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
											AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)	AND OAM.HiringStatusID = 1)
							AND SS.ActionID =  7 								
							AND Ms.ActionTaken = 7 and cm.ClientID<>110
							AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
						AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)
					)
				,'Hired' = 
				(SELECT 
						 Count(1)  
						 from  OfferAcceptedMaster OAM WITH(NOLOCK)	
							inner join OfferAcceptedTXN OAT WITH(NOLOCK)		on OAM.OfferAcceptedID=OAT.OfferAcceptedID
							inner join MultipleSelection MS WITH(NOLOCK)		on MS.MultipleSelectionID=OAT.MultipleSelectionID
							inner join Selection S WITH(NOLOCK)					on S.SelectionID=MS.SelectionID
							inner join RequirementMaster RM WITH(NOLOCK)		on RM.RequirementID=S.RequirementID
							inner join JobTitleMaster JTM WITH(NOLOCK)			on JTM.JobTitleID=RM.JobTitleID
							inner join ClientMaster CM WITH(NOLOCK)				on CM.ClientID=RM.ClientID
							INNER JOIN CategoryMaster CatM WITH (NOLOCK)		on CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export
							inner join RequirementUserTxn RUT WITH(NOLOCK)		on RUT.RequirementID=RM.RequirementID
							inner join CandidateMaster CC WITH(NOLOCK)			on CC.CandidateID=S.CandidateID
							inner join SingleSelection SS WITH(NOLOCK)			on SS.SelectionID=S.SelectionID
							inner join ActionMaster AM WITH(NOLOCK)				on AM.ActionID=SS.ActionID
							inner join HiringStatusMaster HSM WITH(NOLOCK)				on HSM.HiringStatusID=OAM.HiringStatusID
							INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
							LEFT OUTER JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
							LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
							LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
							inner join CountryMaster COUNTRY WITH(NOLOCK)		on COUNTRY.CountryID = RM.CountryID
								WHERE SS.CompanyID =@CompanyID
								AND CAST( ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
											BETWEEN  CAST(ISNULL(@StartDate, ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) ) AS DATE)
												AND CAST(ISNULL(@EndDate, ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) ) AS DATE)	
								AND OAM.HiringStatusID = 2
								AND SS.ActionID =  7 								
								AND Ms.ActionTaken = 7
								AND CM.ClientID <> 110	
								AND ((@IsClient=0 AND 1 = 1) 
									OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
								AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)
							)


		,'NotHired' =
				(SELECT 
					Count(1) 
					 from  OfferAcceptedMaster OAM WITH(NOLOCK)	
						inner join OfferAcceptedTXN OAT WITH(NOLOCK)		on OAM.OfferAcceptedID=OAT.OfferAcceptedID
						inner join MultipleSelection MS WITH(NOLOCK)		on MS.MultipleSelectionID=OAT.MultipleSelectionID
						inner join Selection S WITH(NOLOCK)					on S.SelectionID=MS.SelectionID
						inner join RequirementMaster RM WITH(NOLOCK)		on RM.RequirementID=S.RequirementID
						inner join JobTitleMaster JTM WITH(NOLOCK)			on JTM.JobTitleID=RM.JobTitleID
						inner join ClientMaster CM WITH(NOLOCK)				on CM.ClientID=RM.ClientID
						INNER JOIN CategoryMaster CatM WITH (NOLOCK)		on CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export
						inner join RequirementUserTxn RUT WITH(NOLOCK)		on RUT.RequirementID=RM.RequirementID
						inner join CandidateMaster CC WITH(NOLOCK)			on CC.CandidateID=S.CandidateID
						inner join SingleSelection SS WITH(NOLOCK)			on SS.SelectionID=S.SelectionID
						inner join ActionMaster AM WITH(NOLOCK)				on AM.ActionID=SS.ActionID
						inner join HiringStatusMaster HSM WITH(NOLOCK)		on HSM.HiringStatusID=OAM.HiringStatusID
						inner join CountryMaster COUNTRY WITH(NOLOCK)		on COUNTRY.CountryID = RM.CountryID
						WHERE SS.CompanyID =@CompanyID
							AND ( CAST( ISNULL(oam.ModifiedDate,oam.CreatedDate)  AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)
											AND CAST(ISNULL(@EndDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)	
							AND OAM.HiringStatusID = 3)
							AND SS.ActionID =  7 								
							AND Ms.ActionTaken = 7
							and cm.ClientID<>110
							AND ((@IsClient=0 AND 1 = 1) 
									OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
							AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)
						)
		,'Concluded' =
				(SELECT  
					Count(1)  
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
						inner join CountryMaster COUNTRY WITH(NOLOCK)		on COUNTRY.CountryID = RM.CountryID
					WHERE EPSD.EmploymentProjectStatusMasterID not in (1,10,11)
					 AND SS.CompanyID =@CompanyID
							AND CAST( ISNULL(enddate.EEDate, E.ModifiedDate)  AS DATE) 
										BETWEEN  CAST(ISNULL(@StartDate, ISNULL(enddate.EEDate, E.ModifiedDate) ) AS DATE)
											AND CAST(ISNULL(@EndDate, ISNULL(enddate.EEDate, E.ModifiedDate) ) AS DATE)			
						AND CLI.ClientID <> 110
						AND ((@IsClient=0 AND 1 = 1) 
									OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
						AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)				
					)

							
		SET NOCOUNT OFF;
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END

GO

