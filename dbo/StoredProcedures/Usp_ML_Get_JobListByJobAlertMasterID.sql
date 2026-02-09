CREATE PROCEDURE [dbo].[Usp_ML_Get_JobListByJobAlertMasterID] 
-- ============================================= 
-- Author: Sandip Patel 
-- Create date: 07/05/2020 
-- Description: GET Zipcode wise Open and Active jobs list. 
-- EXEC Usp_ML_Get_JobListByJobAlertMasterID 10 
-- ============================================= 
--Change History 
--Sr,No         Name               Date              CAB ID/Reason                       Changes  
-- 1)         Sunil Jadhav        15 March 2023      AI team request (Neha)        Extended miles range from 30 to 50  
-- 2)         Namira M             15 Apr 2025       AI team request (Deepali)      Change the tables name to CandidateJobAlertLocationTxn
-- ============================================= 
 --DECLARE  
 
@JobAlertMasterID INT = 0 
AS 
     BEGIN 
         BEGIN TRY 
             SET NOCOUNT ON; 
             DECLARE @ZipCode VARCHAR(30)= '', @CityID INT= NULL, @StateID INT= NULL; 
             DECLARE @StartLatitude FLOAT, @StartLongitude FLOAT, @MILES INT= 50; 
             DECLARE @GEO1 GEOGRAPHY; 
              
		   SELECT @ZipCode = [ZIPCode], 
                    @CityID = CM.CityID, 
                    @StateID = SM.StateID 
             FROM [dbo].[CandidateJobAlertLocationTxn] JALT WITH (NOLOCK) 
                  LEFT JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = JALT.CityID 
                  LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = JALT.StateID 
             WHERE CandidateJobAlertID = @JobAlertMasterID; 
 
             IF @ZipCode IS NOT NULL 
                 BEGIN 
                     SELECT @StartLatitude = Latitude, 
                            @StartLongitude = Longitude 
                     FROM Zipcodemaster zm WITH (NOLOCK) 
                          INNER JOIN AddressMaster AM WITH (NOLOCK) ON Am.ZIPCodeID = zm.ZIPCodeID 
                     WHERE ZM.ZIPCode = @ZipCode; 
                     IF @StartLatitude IS NOT NULL 
                        AND @StartLongitude IS NOT NULL 
                         BEGIN 
                             SET @geo1 = GEOGRAPHY ::Point(@StartLatitude, @StartLongitude, 4326); 
                         END; 
                     ELSE 
                         BEGIN 
                             SET @ZipCode = NULL; 
                         END; 
                 END; 
 
             DECLARE @ActiveFiledPos INT= 0, @StartDate DATETIME= DATEADD(wk, DATEDIFF(wk, 0, GETDATE()), 0), @EndDate DATETIME= DATEADD(wk, DATEDIFF(wk, 0, GETDATE()), 5); 
 
             SELECT S.RequirementID, 
                    COUNT(0) AS ActiveFiledPos 
             INTO #ActiveFiledPos 
             FROM Selection S WITH (NOLOCK) 
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID 
                  INNER JOIN OfferAcceptedTXN OTXN WITH (NOLOCK) ON OTXN.MultipleSelectionID = MS.MultipleSelectionID 
                  INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH (NOLOCK) ON EOTXN.OfferAcceptedTXNID = OTXN.OfferAcceptedTXNID 
                  INNER JOIN Employment E ON E.EmploymentOATXNID = EOTXN.EmploymentOATXNID 
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID 
             WHERE RM.RequirementID IN 
             ( 
                 SELECT s.RequirementID 
                 FROM Selection S WITH (NOLOCK) 
                      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID 
                 WHERE MS.ActionTakenDate BETWEEN @StartDate AND @EndDate 
             ) 
             GROUP BY S.RequirementID; 
 
		   Select RequirementID,JobTitleText,RequirementJobDescription INTO #ReqDtl  from ( 
 
		  SELECT DISTINCT 
                            RM.RequirementID, 
                            JTM.JobTitleText, 
                            RM.RequirementJobDescription 
                     FROM RequirementMaster RM WITH (NOLOCK) 
                          INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID 
                          INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID                           INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID 
                          INNER JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID 
                     WHERE RM.CompanyID = 1 
                         AND RST.StatusID IN(1, 6, 11) 
                     AND (((@StateID IS NULL AND @ZipCode IS NULL AND @CityID IS NULL) AND 1=2) 
				 OR 
				 ((@ZipCode IS NOT NULL 
                              AND ROUND((@geo1.STDistance(GEOGRAPHY ::Point(ISNULL(AD.Latitude, 0), ISNULL(AD.Longitude, 0), 4326))) / 1609.344, 2) <= @MILES) 
                     OR (@CityID IS NOT NULL 
                              AND AD.CityID = @CityID) 
                     OR  (@StateID IS NOT NULL 
                              AND AD.StateID = @StateID))) 
			 UNION ALL  
		    SELECT DISTINCT 
                            RM.RequirementID, 
                            JTM.JobTitleText, 
                            RM.RequirementJobDescription 
                     FROM RequirementMaster RM WITH (NOLOCK) 
                          INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID 
                          INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID 
                          INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID 
                          INNER JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID 
                     WHERE RM.CompanyID = 1 
                           AND RM.RequirementID IN 
                     ( 
                         SELECT s.RequirementID 
                         FROM Selection S WITH (NOLOCK) 
                              INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID 
                         WHERE MS.ActionTakenDate BETWEEN @StartDate AND @EndDate 
                     ) 
                         AND (rm.PositionsOpened - ISNULL( 
                                                         ( 
                                                             SELECT T.ActiveFiledPos 
                                                             FROM #ActiveFiledPos T 
                                                             WHERE T.RequirementID = Rm.RequirementID 
                                                         ), 0)) >= 1 
                         AND CAST(RM.CreatedDate AS DATE) <> CAST(GETDATE() AS DATE) 
                         AND RST.StatusID IN(1, 6, 11) 
					  
                     AND (((@StateID IS NULL AND @ZipCode IS NULL AND @CityID IS NULL) AND 1=2) 
				 OR 
				 ((@ZipCode IS NOT NULL 
                              AND ROUND((@geo1.STDistance(GEOGRAPHY ::Point(ISNULL(AD.Latitude, 0), ISNULL(AD.Longitude, 0), 4326))) / 1609.344, 2) <= @MILES) 
                     OR (@CityID IS NOT NULL 
                              AND AD.CityID = @CityID) 
                     OR  (@StateID IS NOT NULL 
                              AND AD.StateID = @StateID))) 
				UNION ALL 
				  SELECT DISTINCT RM.RequirementID, 
                         JTM.JobTitleText, 
                         RM.RequirementJobDescription 
                     FROM RequirementMaster RM WITH (NOLOCK) 
                          INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID 
                          INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID 
                          INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID 
                          INNER JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID 
                     WHERE RM.CompanyID = 1 
                         AND RST.StatusID IN(1, 6, 11) 
						AND IsRemoteLocation = 1		 
				 
				)X 
 
 
 
             IF EXISTS 
             ( 
                 SELECT 1 
                 FROM #ReqDtl 	 
             ) 
                 BEGIN 
                     SELECT DISTINCT 
                            RequirementID, 
                            JobTitleText, 
                            RequirementJobDescription 
                     FROM #ReqDtl; 
                 END 
			  ELSE 
			  BEGIN 
				SELECT null RequirementID, 
                            null JobTitleText, 
                            null RequirementJobDescription 
			  END; 
 
 
			  DROP TABLE #ActiveFiledPos 
			  DROP TABLE #ReqDtl 
 
             SET NOCOUNT OFF; 
         END TRY 
         BEGIN CATCH 
             EXEC dbo.uspErrorHandling; 
         END CATCH; 
     END; 
 
 
 
 
/****** Object:  StoredProcedure [dbo].[Usp_ML_Get_CandidateListforJobMatch]    Script Date: 28-03-2023 16:07:43 ******/ 
SET ANSI_NULLS ON

GO

