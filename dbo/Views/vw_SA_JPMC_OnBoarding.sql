

CREATE VIEW [dbo].[vw_SA_JPMC_OnBoarding]
-- Author: Brijesh Dixit
-- Created On : 10/04/2025
-- Decription : get all data for onboarding..../Replicated from SA   
  
 -- Change History
--Sr.No		Updated date		Updated By		Description 
-- 1.		04-Jul-2022			ravisha			  added more columns for cab 9555  
-- 2.		27-Sep-2023			Brijesh			  CAB 9943 (Added Open date field)
	   AS
         SELECT DISTINCT  RM.CreatedDate AS RequirementReceivedDate,
		 ISNULL(FORMAT(RM.RequirementOpenDate, 'MM/dd/yyyy'),'--') as RequirementOpenDate,
                RM.ClientJobCode AS JPMCRequisition,
                CM.CandidateID,
                CM.FirstName+' '+CM.LastName AS Candidate,
                --RHM.DepartmentName AS Department,
				RM.PositionsOpened AS NoOfPositions,
			    S.SelectionID,
                RM.RequirementID,
                RM.RequirementCode,
			 AD.StateName AS State,
			 AD.CityName AS City,
			 AD.ZipCode AS ZipCode,
			 AD.FullAddress AS Location,
			 AD.CountryID,
                JTM.JobTitleText AS JobTitle,
                --AM.DisplayUserName AS 'AccountManager',
			 --RHM.ClientHiringManagerName AS HiringManager,
                --CONVERT( VARCHAR(9), RR.PayRateToCandidate) AS 'PayRate',
                --CONVERT( VARCHAR(9), RR.BillRateFromClient) AS 'BillRate',
                --RM.ClientName,
                --CCT.ClientContactName,
                ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS StartDate,
               -- EE.EmploymentExpectedEndDate AS ProposedEndDate,
                CASE
                    WHEN CM.Relocation = 1
                    THEN 'Y'
                    ELSE 'N'
                END AS Relocation,
                CASE
                    WHEN(
                        (
                            SELECT COUNT(DISTINCT EmploymentExpectedEndDate)
                            FROM EmploymentEnd EE WITH (NOLOCK)
                            WHERE EE.EmploymentOATXNID = E.EmploymentOATXNID
                        ) > 1)
                    THEN
					(
					    SELECT TOP 1 ModifiedDate
					    FROM EmploymentEnd EE WITH (NOLOCK)
					    WHERE EE.EmploymentOATXNID = E.EmploymentOATXNID
					    ORDER BY ModifiedDate DESC
					)
                    ELSE NULL
                END AS OfferExtended,
			 (
         SELECT TOP 1 SBU.SubmissionDate
         FROM Selection S2 WITH (NOLOCK)
              INNER JOIN SingleSelection SS2 WITH (NOLOCK) ON SS2.SelectionID = S2.SelectionID
              INNER JOIN MultipleSelection MS2 WITH (NOLOCK) ON MS2.SelectionID = S2.SelectionID
              LEFT JOIN dbo.SubmissionTXN AS ST2 WITH (NOLOCK) ON ST2.MultipleSelectionID = MS2.MultipleSelectionID
              LEFT JOIN dbo.SubmissionMaster AS SM1 WITH (NOLOCK) ON SM1.SubmissionID = ST2.SubmissionID
		    LEFT JOIN [dbo].[SubmissionByUser] AS SBU WITH (NOLOCK) ON SM1.SubmissionID = SBU.SubmissionID
         WHERE S.SelectionID = S2.SelectionID AND S2.RequirementID = S.RequirementID 
               AND SM1.SubmissionStatus = 2
               AND MS2.ActionTaken = 3
               AND SS2.ActionID >= 3
     ) AS SubmissionDate,
     (
         SELECT TOP 1 CAST(ID.InterviewDateTime AS DATE)
         FROM InterviewTxn IT WITH (NOLOCK)
              INNER JOIN InterViewDetail ID WITH (NOLOCK) ON ID.InterviewID = IT.InterviewID
              INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = IT.MultipleSelectionID
              INNER JOIN Selection S1 WITH (NOLOCK) ON S1.SelectionID = MS1.SelectionID
         WHERE MS1.ActionTaken = 5
			AND S1.SelectionID = S.SelectionID AND S1.RequirementID = S.RequirementID 
               AND ID.InterviewResultID NOT IN(1,2)
         ORDER BY ID.InterviewDetailID ASC
     ) AS Interview1,
     (
         SELECT STUFF(
                     (
                         SELECT TOP 1 ', '+CHM.ClientHiringManagerName
                         FROM ClientHiringManagerMaster CHM
                              JOIN InterviewMaster IM WITH (NOLOCK) ON IM.ClientHiringManagerID = CHM.ClientHiringManagerID
                              JOIN InterviewDetail ID WITH (NOLOCK) ON ID.InterviewID = IM.InterviewID
                              JOIN InterviewTXN IT WITH (NOLOCK) ON IT.InterviewID = ID.InterviewID
                              INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = IT.MultipleSelectionID
                              INNER JOIN Selection S1 WITH (NOLOCK) ON S1.SelectionID = MS1.SelectionID
                         WHERE ID.InterviewResultID NOT IN(1,2)
                               AND MS1.ActionTaken = 5
						 AND S1.SelectionID = S.SelectionID AND S1.RequirementID = S.RequirementID 
                         ORDER BY ID.InterviewDetailID ASC
                         FOR XML PATH('')
                     ), 1, 1, '')
     ) AS Interviewer1,
            CASE
                WHEN
			  (
				 SELECT COUNT(0)
				 FROM InterviewTxn IT WITH (NOLOCK)
					 INNER JOIN InterViewDetail ID WITH (NOLOCK) ON ID.InterviewID = IT.InterviewID
					 INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = IT.MultipleSelectionID
					 INNER JOIN Selection S1 WITH (NOLOCK) ON S1.SelectionID = MS1.SelectionID
				 WHERE  MS1.ActionTaken = 5
				    AND S1.SelectionID = S.SelectionID AND S1.RequirementID = S.RequirementID 
				    AND ID.InterviewResultID NOT IN(1,2)
			  ) > 1
                THEN
			  (
				 SELECT TOP 1 CAST(ID.InterviewDateTime AS DATE)
				 FROM InterviewTxn IT WITH (NOLOCK)
					 INNER JOIN InterViewDetail ID WITH (NOLOCK) ON ID.InterviewID = IT.InterviewID
					 INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = IT.MultipleSelectionID
					 INNER JOIN Selection S1 WITH (NOLOCK) ON S1.SelectionID = MS1.SelectionID
				 WHERE MS1.ActionTaken = 5
					  AND S1.SelectionID = S.SelectionID AND S1.RequirementID = S.RequirementID 
					  AND ID.InterviewResultID NOT IN(1,2)
				 ORDER BY ID.InterviewDetailID DESC
			  )
                ELSE NULL
            END AS Interview2,
            CASE
                WHEN
				 (
					SELECT COUNT(0)
					FROM InterviewTxn IT WITH (NOLOCK)
						INNER JOIN InterViewDetail ID WITH (NOLOCK) ON ID.InterviewID = IT.InterviewID
						INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = IT.MultipleSelectionID
						INNER JOIN Selection S1 WITH (NOLOCK) ON S1.SelectionID = MS1.SelectionID
					WHERE MS1.ActionTaken = 5
						 AND S1.SelectionID = S.SelectionID AND S1.RequirementID = S.RequirementID 
						 AND ID.InterviewResultID NOT IN(1,2)
				 ) > 1
                THEN
				 (
				 (
					SELECT STUFF(
							  (
								 SELECT TOP 1 ', '+CHM.ClientHiringManagerName
								 FROM ClientHiringManagerMaster CHM
									 JOIN InterviewMaster IM WITH (NOLOCK) ON IM.ClientHiringManagerID = CHM.ClientHiringManagerID
									 JOIN InterviewDetail ID WITH (NOLOCK) ON ID.InterviewID = IM.InterviewID
									 JOIN InterviewTXN IT WITH (NOLOCK) ON IT.InterviewID = ID.InterviewID
									 INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = IT.MultipleSelectionID
									 INNER JOIN Selection S1 WITH (NOLOCK) ON S1.SelectionID = MS1.SelectionID
								 WHERE ID.InterviewResultID NOT IN(1,2)
									 AND MS1.ActionTaken = 5
									 AND S1.SelectionID = S.SelectionID AND S1.RequirementID = S.RequirementID 
								 ORDER BY ID.InterviewDetailID DESC
								 FOR XML PATH('')
							  ), 1, 1, '')
				 )
				 )
                ELSE NULL
            END AS Interviewer2,


			 CM1.CategoryName as JobCategory,
			 CAST(RM.ClientJobCode AS VARCHAR(100)) AS [Role],
			 NULL OnsiteTour,
			 NULL TourHost,			 
			 (SELECT ISNULL(StartDate,CAST('01/01/1970' AS DATEtime)) FROM DrugTestStartTxn DST WITH(NOLOCK) JOIN DrugTest DT WITH(NOLOCK) ON DST.DrugTestID = DT.DrugTestID  WHERE DT.BackgroundAndDrugCheckID = HBDT.BackgroundAndDrugCheckID) AS DrugTestInitiated,	
			 (SELECT ISNULL(EndDate,CAST('01/01/1970' AS DATEtime)) FROM DrugTestEndTxn DET WITH(NOLOCK) JOIN DrugTest DT WITH(NOLOCK) ON DET.DrugTestID = DT.DrugTestID  WHERE DT.BackgroundAndDrugCheckID = HBDT.BackgroundAndDrugCheckID) AS DrugTestCompleted,			 
			 (SELECT ISNULL(StartDate,CAST('01/01/1970' AS DATEtime)) FROM HiringBackgroundAndDrugCheckStartTxn BST WITH(NOLOCK) WHERE BST.BackgroundAndDrugCheckID = HBDT.BackgroundAndDrugCheckID) AS BackGroundInitiated,	
			 (SELECT ISNULL(EndDate,CAST('01/01/1970' AS DATEtime)) FROM HiringBackgroundAndDrugCheckEndTxn BET WITH(NOLOCK) WHERE BET.BackgroundAndDrugCheckID = HBDT.BackgroundAndDrugCheckID) AS BackGroundCompleted,
			 HiringManager = STUFF(
                                 (
                                     SELECT ', '+CHMM.ClientHiringManagerName
                                     FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)
                                          INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID
                                     WHERE RM.RequirementID = RHMT.RequirementID
                                     FOR XML PATH('')
                                 ), 1, 1, ''),
            Dept.DepartmentName AS Department,
		  JT.JobTypeText AS JobType,
		  RM.ClientID,
		  OAM.OfferAcceptedID As OfferID,
		   RM.DueDate,
		  RM.CreatedDate,
		   ISNULL(RM.PositionsOpened, 0) AS PositionsOpened,
		  COALESCE(Ad.CityName+', ', '')+COALESCE(AD.StateShortName+' ', '')+ISNULL(AD.ZIPCode, '') AS ShortLocation,
		  SiteTourDate = '',
		  MS.ActionTakenDate,
		  OAM.CreatedDate AS OfferDate,
		  ClientAccountTypeID,
		  CM.CandidateCode,
		  CM.CompanyID as CandidateCompany
         FROM Selection S WITH (NOLOCK)
              INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
              INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
              INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
			  INNER JOIN ClientMaster Cl WITH(NOLOCK) ON Cl.ClientID = RM.ClientID
		    LEFT JOIN DepartmentMaster Dept WITH (NOLOCK) ON Dept.DepartmentID = RM.DepartmentID
              --INNER JOIN CategoryMaster Cat WITH (NOLOCK) ON Cat.CategoryID = RM.CategoryID
              INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.[RequirementID] = RL.[RequirementID]
              INNER JOIN [dbo].[Beta_vw_AddressDetail] AD WITH (NOLOCK) ON RL.[AddressID] = AD.[AddressID]

              INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
              --LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
              --LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON RUT.AccountManager = AM.UserID
              
              INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
              INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
              INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
              INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
              LEFT JOIN OnBoardingStatusTxn OBST WITH (NOLOCK) ON OBST.OfferAcceptedID = OAM.OfferAcceptedID
              LEFT JOIN HiringBackgroundAndDrugCheck HBDT WITH (NOLOCK) ON HBDT.OfferAcceptedID = OAT.OfferAcceptedID
              LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = OAT.OfferAcceptedTXNID
              LEFT JOIN EmploymentMaster EM WITH (NOLOCK) ON EM.CandidateID = CM.CandidateID
              LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EM.EmploymentMasterID = EOAT.EmploymentMasterID
			  LEFT OUTER JOIN CategoryMaster CM1 WITH(NOLOCK) ON CM1.CategoryID = RM.CategoryID
              INNER JOIN jobtypeMaster JT WITH (NOLOCK) ON JT.JobTypeID = RM.JobTypeID
              LEFT JOIN 
			 (SELECT TOP 1 RHM1.RequirementID,  CHM.ClientHiringManagerName, DM.DepartmentName FROM
			 [dbo].[RequirementHiringManagerTxn] RHM1 WITH(NOLOCK)
				LEFT JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID = RHM1.ClientHiringManagerID
				LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON DM.DepartmentID = CHM.DepartmentID
			) RHM ON RHM.RequirementID = RM.RequirementID			
         WHERE SS.ActionID = 7
		       AND MS.ActionTaken = 7
               AND HSM.HiringStatusID = 1
               AND S.CompanyID = 14
               --AND RM.ClientID = 7

GO

