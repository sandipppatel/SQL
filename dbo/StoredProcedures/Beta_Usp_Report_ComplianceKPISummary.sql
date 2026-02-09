CREATE PROCEDURE [Beta_Usp_Report_ComplianceKPISummary] 

/*------------------------------------------------------------------
Author		: Sweta Rana
Creadted On	: 13-12-2019
Description	: Generate Rangam Cares KPI Summary for report.
Parameters	: 
Exec [dbo].[Beta_Usp_Report_ComplianceKPISummary] 244, 
			  @StartDate   = '2019-01-01',
			  @EndDate   = '2019-12-31',
			 @Kpitype= 1,
			 @CompanyID= 1,
			 @ReportTypeID=1

-- THis is to be calcultaed for Aashita and PrakashChavda
-- Get all the OfferAccepted of executive under Aashita , check if Final Audit pass id done
-- If Yes  get number of days required for Process 
-- Average of each is Audit pass KPI for Aashita

--For Compliance Other paramters 
-- JOIN WITH Above OfferAccptedID to  Compliance Parameters OfferAcceptedID 
-- Other Paramters Weightage is 30% Totla , we have 8 Paramters so each Paramters will weight 3.75


----------------------------------------------------------------------*/

@UserID    INT      = 0,
@StartDate DATETIME = NULL, ---'2019-01-01 00:00:00.000', --'2018-01-01'	   
@EndDate   DATETIME = NULL, ---'2019-12-31 00:00:00.000',--'2018-01-31'
@Kpitype   INT      = 0,
@CompanyID TINYINT  = 1,
@ReportTypeID INT = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @PYearStartDate DATETIME= NULL, @PYearEndDate DATETIME= NULL, @CalVal INT= 0;
             DECLARE @RoleID INT= 0;
             SET @RoleID =
             (
                 SELECT RoleID
                 FROM UserMaster
                 WHERE UserID = @UserID
             );
             IF @Kpitype = 2
                 BEGIN
                     IF DATEDIFF(day, @StartDate, @EndDate) <= 31
                         BEGIN
                             SET @PYearStartDate = DATEADD(Month, -1, @StartDate);
                             SET @PYearEndDate = DATEADD(day, -1, @StartDate);
                         END;
                     ELSE
                     IF DATEDIFF(day, @StartDate, @EndDate) BETWEEN 32 AND 93
                         BEGIN
                             SET @PYearStartDate = DATEADD(QUARTER, -1, @StartDate);
                             SET @PYearEndDate = DATEADD(day, -1, @StartDate);
                         END;
                     ELSE
                         BEGIN
                             SET @PYearStartDate = DATEADD(YEAR, -1, @StartDate);
                             SET @PYearEndDate = DATEADD(YEAR, -1, @EndDate);
                         END;;
                 END;
             ELSE
                 BEGIN
                     SET @PYearStartDate = DATEADD(YEAR, -1, @StartDate);
                     SET @PYearEndDate = DATEADD(YEAR, -1, @EndDate);
                 END;
             IF DATEDIFF(day, @StartDate, @EndDate) <= 31
                 BEGIN
                     SET @CalVal = 1;
                 END;
             ELSE
             IF DATEDIFF(day, @StartDate, @EndDate) BETWEEN 32 AND 93
                 BEGIN
                     SET @CalVal = 3;
                 END;
             ELSE
                 BEGIN
                     SET @CalVal = 12;
                 END;;
             IF OBJECT_ID('tempdb..#CurrentYearCompliacnetempCount') IS NOT NULL
                 BEGIN
                     DROP TABLE #CurrentYearCompliacnetempCount;
                 END;
             CREATE TABLE #CurrentYearCompliacnetempCount
             (UserID                              INT,
              Username                            VARCHAR(50),
              Years                               INT,
              AuditPass                           FLOAT,
              UpdatedI9Folder                     FLOAT,
              UpdatedFolderWithHealthBenefitsForm FLOAT,
              HeathInsuranceWaivers               FLOAT,
              EEOCFiling                          FLOAT,
              ErisaCompliance                     FLOAT,
              Wotc                                FLOAT,
              ClientDocumentsSignedUploaded       FLOAT,
              ClientDocumentsExpirationManagment  FLOAT,
              TotalCount                          INT
             );
             IF OBJECT_ID('tempdb..#PreYearCompliacnetempCount') IS NOT NULL
                 BEGIN
                     DROP TABLE #PreYearCompliacnetempCount;
                 END;
             CREATE TABLE #PreYearCompliacnetempCount
             (UserID                              INT,
              Username                            VARCHAR(50),
              Years                               INT,
              AuditPass                           FLOAT,
              UpdatedI9Folder                     FLOAT,
              UpdatedFolderWithHealthBenefitsForm FLOAT,
              HeathInsuranceWaivers               FLOAT,
              EEOCFiling                          FLOAT,
              ErisaCompliance                     FLOAT,
              Wotc                                FLOAT,
              ClientDocumentsSignedUploaded       FLOAT,
              ClientDocumentsExpirationManagment  FLOAT,
              TotalCount                          INT
             );

             --CURRENT YEAR -- 
             -- START -- 

             ;WITH ClientHiringDocsDetails
                  AS (SELECT ClientHiringDocumentID,
                             UR.UserID,
                             EOAT.EmploymentOATXNID,
                             RM.ClientID,
                             S.SelectionID,
                             S.CandidateID,
                             CHD.ClientDocumentOnContractID,
                             CASE
                                 WHEN FinalAuditCompleteDate IS NULL
                                 THEN 0
                                 ELSE
                      (
                          SELECT dbo.UDF_GetWorkDaysRemoveWeekend(OAM.CreatedDate, FinalAuditCompleteDate)
                      )
                             END AS DaysToComplete,
                             OAM.OfferAcceptedID
                      FROM Selection S WITH (NOLOCK)
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                           INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                           LEFT JOIN
                      (
                          SELECT OfferAcceptedID,
                                 ISNULL(ModifiedDate, CreatedDate) AS ModifiedDate,
                                 OnBoardingStatusID,
                                 Createdby,
                                 ROW_NUMBER() OVER(PARTITION BY OfferAcceptedID ORDER BY ISNULL(ModifiedDate, CreatedDate) DESC) destrank
                          FROM OnBoardingStatusTxn WITH (NOLOCK)
                      ) OBSTxn ON OBSTxn.OfferAcceptedID = OAM.OfferAcceptedID
                                  AND OBSTxn.destrank = 1
                           LEFT JOIN OnBoardingExecutiveTxn OBET WITH (NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN OnBoardingStatusMaster OBETST WITH (NOLOCK) ON OBETST.OnBoardingStatusID = OBSTxn.OnBoardingStatusID
                           LEFT JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID = OBET.UserID
                           LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                           RIGHT JOIN ClientHiringDocument CHD WITH (NOLOCK) ON CHD.EmploymentOATXNID = EOAT.EmploymentOATXNID
                      WHERE SS.CompanyID = @CompanyID
                            AND SS.ActionID = 7
                            AND MS.ActionTaken = 7
                            AND HSM.HiringStatusID = 1
                            AND UR.RoleID = 25 -- Onbaording Role
                            AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate))
             --AND UR.UserID = @UserID

             ), Clienthiringdocs
                  AS (SELECT UserID,
                             CHDID.EmploymentOATXNID,
                             CHDID.OfferAcceptedID,
                             CHDID.ClientID,
                             COUNT(1) AS TotalDocs,
                             SUM(CASE
                                     WHEN CHD.IsDocumentVerified = 1
                                     THEN 1.00
                                     ELSE 0.00
                                 END) AS TotalVerifiedDocs,
                      (
                          SELECT COUNT(DM.DocumentName)
                          FROM dbo.DocumentMaster AS DM WITH (NOLOCK)
                               INNER JOIN dbo.ClientDocumentOnContract AS CDM WITH (NOLOCK) ON CDM.DocumentID = DM.DocumentID
                               INNER JOIN dbo.ClientContractTypeDocument AS CDMC WITH (NOLOCK) ON CDMC.ClientContractTypeDocumentID = CDM.ClientContractTypeDocumentID
                          WHERE CDMC.ClientID = CHDID.ClientID
                      ) AS TotalClientDocs,
                             (SUM(CASE
                                      WHEN CHDID.ClientDocumentOnContractID IS NOT NULL
                                      THEN 1.00
                                      ELSE 0.00
                                  END)) AS TotalMappedClientDocs,
                             SUM(DaysToComplete) AS FinalDaysToComplete
                      FROM ClientHiringDocsDetails CHDID
                           LEFT JOIN ClientHiringDocument CHD WITH (NOLOCK) ON CHDID.ClientHiringDocumentID = CHD.ClientHiringDocumentID
                      --Where UserID = @UserID
                      GROUP BY UserID,
                               CHDID.EmploymentOATXNID,
                               CHDID.ClientID,
                               CHDID.OfferAcceptedID)

                  SELECT CHD.UserID,
                         CHD.OfferAcceptedID,
                         AuditPass =
                  (
                      SELECT CASE
                                 WHEN TotalMappedClientDocs = TotalClientDocs
                                 THEN CASE
                                          WHEN TotalVerifiedDocs = TotalClientDocs
                                          THEN CASE
                                                   WHEN FinalDaysToComplete <= 5.00
                                                   THEN 10.00
                                                   ELSE 0.00
                                               END
                                          ELSE 0.00
                                      END
                                 ELSE 0.00
                             END
                  ),
                         ParentUserID
                  INTO #FinalAuditOfDocuments
                  FROM Clienthiringdocs CHD WITH (NOLOCK)
                  LEFT JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = CHD.UserID;
             ;WITH HRComp
                  AS (SELECT ParentUserID,
                             AuditPass,
                      (
                          SELECT CASE
                                     WHEN UpdatedI9Folder IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS UpdatedI9Folder, -- 30% Weightage / 8 paramters = 3.75 for each paramter
                      (
                          SELECT CASE
                                     WHEN UpdatedFolderWithHealthBenefitsForm IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS UpdatedFolderWithHealthBenefitsForm,
                      (
                          SELECT CASE
                                     WHEN HeathInsuranceWaivers IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS HeathInsuranceWaivers,
                      (
                          SELECT CASE
                                     WHEN EEOCFiling IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS EEOCFiling,
                      (
                          SELECT CASE
                                     WHEN ErisaCompliance IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS ErisaCompliance,
                      (
                          SELECT CASE
                                     WHEN Wotc IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS Wotc,
                      (
                          SELECT CASE
                                     WHEN ClientDocumentsSignedUploaded IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS ClientDocumentsSignedUploaded,
                      (
                          SELECT CASE
                                     WHEN ClientDocumentsExpirationManagment IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS ClientDocumentsExpirationManagment
                      FROM #FinalAuditOfDocuments FD
                           LEFT JOIN ComplianceParamters CP ON FD.OfferAcceptedID = CP.OfferAcceptedID)
                  INSERT INTO #CurrentYearCompliacnetempCount
                  (UserID,
                   Username,
                   Years,
                   AuditPass,
                   UpdatedI9Folder,
                   UpdatedFolderWithHealthBenefitsForm,
                   HeathInsuranceWaivers,
                   EEOCFiling,
                   ErisaCompliance,
                   Wotc,
                   ClientDocumentsSignedUploaded,
                   ClientDocumentsExpirationManagment,
                   TotalCount
                  )
                         SELECT  Um.UserID,
						  UM.DisplayUserName,
                                Years = DATEPART(YEAR, @EndDate),
                                ISNULL(ROUND(CAST(AVG(ISNULL(AuditPass, 0)) AS FLOAT), 2), 0) AuditPass,
                                ISNULL(ROUND(CAST(AVG(ISNULL(UpdatedI9Folder, 0)) AS FLOAT), 2), 0) UpdatedI9Folder,
                                ISNULL(ROUND(CAST(AVG(ISNULL(UpdatedFolderWithHealthBenefitsForm, 0)) AS FLOAT), 2), 0) UpdatedFolderWithHealthBenefitsForm,
                                ISNULL(ROUND(CAST(AVG(ISNULL(HeathInsuranceWaivers, 0)) AS FLOAT), 2), 0) HeathInsuranceWaivers,
                                ISNULL(ROUND(CAST(AVG(ISNULL(EEOCFiling, 0)) AS FLOAT), 2), 0) EEOCFiling,
                                ISNULL(ROUND(CAST(AVG(ISNULL(ErisaCompliance, 0)) AS FLOAT), 2), 0) ErisaCompliance,
                                ISNULL(ROUND(CAST(AVG(ISNULL(Wotc, 0)) AS FLOAT), 2), 0) Wotc,
                                ISNULL(ROUND(CAST(AVG(ISNULL(ClientDocumentsSignedUploaded, 0)) AS FLOAT), 2), 0) ClientDocumentsSignedUploaded,
                                ISNULL(ROUND(CAST(AVG(ISNULL(ClientDocumentsExpirationManagment, 0)) AS FLOAT), 2), 0) ClientDocumentsExpirationManagment,
						  COUNT(1) As TotalCount
						  FROM UserMaster UM WITH (NOLOCK)
					   LEFT JOIN UserRoles UR WITH (NOLOCK) ON UM.UserID = UR.UserID
					   LEFT JOIN HRComp HC  WITH (NOLOCK) ON HC.ParentUserID = UM.UserID
					   WHERE UR.RoleID = 25
					    AND -- ONBOARDING ROLE NEEDS TO BE REPLACED WITH COMPLIANCE ROLE
                               EXISTS
                         (
                             SELECT 1
                             FROM UserRoles WITH (NOLOCK)
                             WHERE UserID = HC.ParentUserID
                                   AND (RoleID = 5
                                        OR RoleID = 17)
                         ) -- HR OR HR Manager Role
					    GROUP BY UM.DisplayUserName,
                                  Um.UserID,
                                  HC.ParentUserID;

                         
             --END --
             --PREVIOUS YEAR ---
             ----START -- 
            ;WITH PClientHiringDocsDetails
                  AS (SELECT ClientHiringDocumentID,
                             UR.UserID,
                             EOAT.EmploymentOATXNID,
                             RM.ClientID,
                             S.SelectionID,
                             S.CandidateID,
                             CHD.ClientDocumentOnContractID,
                             CASE
                                 WHEN FinalAuditCompleteDate IS NULL
                                 THEN 0
                                 ELSE
                      (
                          SELECT dbo.UDF_GetWorkDaysRemoveWeekend(OAM.CreatedDate, FinalAuditCompleteDate)
                      )
                             END AS DaysToComplete,
                             OAM.OfferAcceptedID
                      FROM Selection S WITH (NOLOCK)
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                           INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                           LEFT JOIN
                      (
                          SELECT OfferAcceptedID,
                                 ISNULL(ModifiedDate, CreatedDate) AS ModifiedDate,
                                 OnBoardingStatusID,
                                 Createdby,
                                 ROW_NUMBER() OVER(PARTITION BY OfferAcceptedID ORDER BY ISNULL(ModifiedDate, CreatedDate) DESC) destrank
                          FROM OnBoardingStatusTxn WITH (NOLOCK)
                      ) OBSTxn ON OBSTxn.OfferAcceptedID = OAM.OfferAcceptedID
                                  AND OBSTxn.destrank = 1
                           LEFT JOIN OnBoardingExecutiveTxn OBET WITH (NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN OnBoardingStatusMaster OBETST WITH (NOLOCK) ON OBETST.OnBoardingStatusID = OBSTxn.OnBoardingStatusID
                           LEFT JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID = OBET.UserID
                           LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                           RIGHT JOIN ClientHiringDocument CHD WITH (NOLOCK) ON CHD.EmploymentOATXNID = EOAT.EmploymentOATXNID
                      WHERE SS.CompanyID = @CompanyID
                            AND SS.ActionID = 7
                            AND MS.ActionTaken = 7
                            AND HSM.HiringStatusID = 1
                            AND UR.RoleID = 25
                            AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @PYearStartDate AND @PYearEndDate))

             ), PClienthiringdocs
                  AS (SELECT UserID,
                             CHDID.EmploymentOATXNID,
                             CHDID.OfferAcceptedID,
                             CHDID.ClientID,
                             COUNT(1) AS TotalDocs,
                             SUM(CASE
                                     WHEN CHD.IsDocumentVerified = 1
                                     THEN 1.00
                                     ELSE 0.00
                                 END) AS TotalVerifiedDocs,
                      (
                          SELECT COUNT(DM.DocumentName)
                          FROM dbo.DocumentMaster AS DM WITH (NOLOCK)
                               INNER JOIN dbo.ClientDocumentOnContract AS CDM WITH (NOLOCK) ON CDM.DocumentID = DM.DocumentID
                               INNER JOIN dbo.ClientContractTypeDocument AS CDMC WITH (NOLOCK) ON CDMC.ClientContractTypeDocumentID = CDM.ClientContractTypeDocumentID
                          WHERE CDMC.ClientID = CHDID.ClientID
                      ) AS TotalClientDocs,
                             (SUM(CASE
                                      WHEN CHDID.ClientDocumentOnContractID IS NOT NULL
                                      THEN 1.00
                                      ELSE 0.00
                                  END)) AS TotalMappedClientDocs,
                             SUM(DaysToComplete) AS FinalDaysToComplete
                      FROM PClientHiringDocsDetails CHDID
                           LEFT JOIN ClientHiringDocument CHD WITH (NOLOCK) ON CHDID.ClientHiringDocumentID = CHD.ClientHiringDocumentID
                      --Where UserID = @UserID
                      GROUP BY UserID,
                               CHDID.EmploymentOATXNID,
                               CHDID.ClientID,
                               CHDID.OfferAcceptedID)

                  SELECT CHD.UserID,
                         CHD.OfferAcceptedID,
                         AuditPass =
                  (
                      SELECT CASE
                                 WHEN TotalMappedClientDocs = TotalClientDocs
                                 THEN CASE
                                          WHEN TotalVerifiedDocs = TotalClientDocs
                                          THEN CASE
                                                   WHEN FinalDaysToComplete <= 5.00
                                                   THEN 10.00
                                                   ELSE 0.00
                                               END
                                          ELSE 0.00
                                      END
                                 ELSE 0.00
                             END
                  ),
                         ParentUserID
                  INTO #PFinalAuditOfDocuments
                  FROM PClienthiringdocs CHD WITH (NOLOCK)
                       LEFT JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = CHD.UserID;
            ;WITH PHRComp
                  AS (SELECT ParentUserID,
                             AuditPass,
                      (
                          SELECT CASE
                                     WHEN UpdatedI9Folder IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS UpdatedI9Folder, -- 30% Weightage / 8 paramters = 3.75 for each paramter
                      (
                          SELECT CASE
                                     WHEN UpdatedFolderWithHealthBenefitsForm IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS UpdatedFolderWithHealthBenefitsForm,
                      (
                          SELECT CASE
                                     WHEN HeathInsuranceWaivers IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS HeathInsuranceWaivers,
                      (
                          SELECT CASE
                                     WHEN EEOCFiling IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS EEOCFiling,
                      (
                          SELECT CASE
                                     WHEN ErisaCompliance IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS ErisaCompliance,
                      (
                          SELECT CASE
                                     WHEN Wotc IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS Wotc,
                      (
                          SELECT CASE
                                     WHEN ClientDocumentsSignedUploaded IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS ClientDocumentsSignedUploaded,
                      (
                          SELECT CASE
                                     WHEN ClientDocumentsExpirationManagment IS NULL
                                     THEN 0
                                     ELSE 3.75
                                 END
                      ) AS ClientDocumentsExpirationManagment
                      FROM #PFinalAuditOfDocuments FD
                           INNER JOIN ComplianceParamters CP ON FD.OfferAcceptedID = CP.OfferAcceptedID)
                  INSERT INTO #PreYearCompliacnetempCount
                  (UserID,
                   Username,
                   Years,
                   AuditPass,
                   UpdatedI9Folder,
                   UpdatedFolderWithHealthBenefitsForm,
                   HeathInsuranceWaivers,
                   EEOCFiling,
                   ErisaCompliance,
                   Wotc,
                   ClientDocumentsSignedUploaded,
                   ClientDocumentsExpirationManagment,
                   TotalCount
                  )
                         SELECT  Um.UserID,
						  UM.DisplayUserName,
                                Years = DATEPART(YEAR, @PYearEndDate),
                                ISNULL(ROUND(CAST(AVG(ISNULL(AuditPass, 0)) AS FLOAT), 2), 0) AuditPass,
                                ISNULL(ROUND(CAST(AVG(ISNULL(UpdatedI9Folder, 0)) AS FLOAT), 2), 0) UpdatedI9Folder,
                                ISNULL(ROUND(CAST(AVG(ISNULL(UpdatedFolderWithHealthBenefitsForm, 0)) AS FLOAT), 2), 0) UpdatedFolderWithHealthBenefitsForm,
                                ISNULL(ROUND(CAST(AVG(ISNULL(HeathInsuranceWaivers, 0)) AS FLOAT), 2), 0) HeathInsuranceWaivers,
                                ISNULL(ROUND(CAST(AVG(ISNULL(EEOCFiling, 0)) AS FLOAT), 2), 0) EEOCFiling,
                                ISNULL(ROUND(CAST(AVG(ISNULL(ErisaCompliance, 0)) AS FLOAT), 2), 0) ErisaCompliance,
                                ISNULL(ROUND(CAST(AVG(ISNULL(Wotc, 0)) AS FLOAT), 2), 0) Wotc,
                                ISNULL(ROUND(CAST(AVG(ISNULL(ClientDocumentsSignedUploaded, 0)) AS FLOAT), 2), 0) ClientDocumentsSignedUploaded,
                                ISNULL(ROUND(CAST(AVG(ISNULL(ClientDocumentsExpirationManagment, 0)) AS FLOAT), 2), 0) ClientDocumentsExpirationManagment,
						  COUNT(1) As TotalCount
                         FROM UserMaster UM WITH (NOLOCK)
					   LEFT JOIN UserRoles UR WITH (NOLOCK) ON UM.UserID = UR.UserID
					   LEFT JOIN PHRComp HC  WITH (NOLOCK) ON HC.ParentUserID = UM.UserID
					   WHERE UR.RoleID = 25
					    AND -- ONBOARDING ROLE NEEDS TO BE REPLACED WITH COMPLIANCE ROLE
                               EXISTS
                         (
                             SELECT 1
                             FROM UserRoles WITH (NOLOCK)
                             WHERE UserID = HC.ParentUserID
                                   AND (RoleID = 5
                                        OR RoleID = 17)
                         ) -- HR OR HR Manager Role
					    GROUP BY UM.DisplayUserName,
                                  Um.UserID,
                                  HC.ParentUserID;

             --END --
		   
		   -- WHEN THERE IS Record for 1 year and Not for Other 
		    --Start --
		  DECLARE @CurrentYearCount INT=0,@PYearCount INT=0
				SET @CurrentYearCount = (SELECT ISNULL(Count(UserID),0) FROM  #CurrentYearCompliacnetempCount WITH(NOLOCK)) 
				SET @PYearCount = (SELECT ISNULL(Count(UserID),0) FROM  #PreYearCompliacnetempCount WITH(NOLOCK))
				 
				IF(@CurrentYearCount = 0 AND @PYearCount > 0)
				    BEGIN
					 INSERT INTO #CurrentYearCompliacnetempCount (UserID,
                   Username,
                   Years,
                   AuditPass,
                   UpdatedI9Folder,
                   UpdatedFolderWithHealthBenefitsForm,
                   HeathInsuranceWaivers,
                   EEOCFiling,
                   ErisaCompliance,
                   Wotc,
                   ClientDocumentsSignedUploaded,
                   ClientDocumentsExpirationManagment,
                   TotalCount
                  )
					 SELECT @UserID,UM.DisplayUserName,DATEPART(YEAR,@EndDate),0,0,0,0,0,0,0,0,0,1
				      FROM UserMaster UM WITH (NOLOCK)
				      WHERE UM.UserID=@UserID

				    END
				IF(@PYearCount = 0 AND @CurrentYearCount > 0)
				    BEGIN
					 INSERT INTO #PreYearCompliacnetempCount  (UserID,
                   Username,
                   Years,
                   AuditPass,
                   UpdatedI9Folder,
                   UpdatedFolderWithHealthBenefitsForm,
                   HeathInsuranceWaivers,
                   EEOCFiling,
                   ErisaCompliance,
                   Wotc,
                   ClientDocumentsSignedUploaded,
                   ClientDocumentsExpirationManagment,
                   TotalCount
                  )
					 SELECT @UserID,UM.DisplayUserName,DATEPART(YEAR,@EndDate),0,0,0,0,0,0,0,0,0,1
				      FROM UserMaster UM WITH (NOLOCK)
				      WHERE UM.UserID=@UserID
				    END
				--END--
			 

			  --------FINAL QUERY ------

	   --------START --------

		   SELECT  DISTINCT UM.DisplayUserName,
                    CAST(T.UserID AS INT) as UserID,
				CAST (ISNULL(T.AuditPass, 0) AS decimal(5,2)) AS AuditPass,
                    CAST(70 AS decimal(5,2)) AS GoalAuditPass,
                    CAST ((ISNULL(T.AuditPass, 0) * 100 / 70) AS decimal(5,2)) AS AchievementVsGoalAuditPass,
				CAST (ISNULL(T.UpdatedI9Folder, 0) AS decimal(5,2)) AS UpdatedI9Folder,
                    CAST(3.75 AS decimal(5,2)) AS GoalUpdatedI9Folder,
                    CAST ((ISNULL(T.UpdatedI9Folder, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalUpdatedI9Folder,
				CAST (ISNULL(T.UpdatedFolderWithHealthBenefitsForm, 0) AS decimal(5,2)) AS UpdatedFolderWithHealthBenefitsForm,
                    CAST(3.75 AS decimal(5,2)) AS GoalUpdatedFolderWithHealthBenefitsForm,
                    CAST ((ISNULL(T.UpdatedFolderWithHealthBenefitsForm, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalUpdatedFolderWithHealthBenefitsForm,
				CAST (ISNULL(T.HeathInsuranceWaivers, 0) AS decimal(5,2)) AS HeathInsuranceWaivers,
                    CAST(3.75 AS decimal(5,2)) AS GoalHeathInsuranceWaivers,
                    CAST ((ISNULL(T.HeathInsuranceWaivers, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalHeathInsuranceWaivers,
				CAST (ISNULL(T.EEOCFiling, 0) AS decimal(5,2)) AS EEOCFiling,
                    CAST(3.75 AS decimal(5,2)) AS GoalEEOCFiling,
                    CAST ((ISNULL(T.EEOCFiling, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalEEOCFiling,
				CAST (ISNULL(T.ErisaCompliance, 0) AS decimal(5,2)) AS ErisaCompliance,
                    CAST(3.75 AS decimal(5,2)) AS GoalErisaCompliance,
                    CAST ((ISNULL(T.ErisaCompliance, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalErisaCompliance,
				CAST (ISNULL(T.Wotc, 0) AS decimal(5,2)) AS Wotc,
                    CAST(3.75 AS decimal(5,2)) AS GoalWotc,
                    CAST ((ISNULL(T.Wotc, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalWotc,
				CAST (ISNULL(T.ClientDocumentsSignedUploaded, 0) AS decimal(5,2)) AS ClientDocumentsSignedUploaded,
                    CAST(3.75 AS decimal(5,2)) AS GoalClientDocumentsSignedUploaded,
                    CAST ((ISNULL(T.ClientDocumentsSignedUploaded, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalClientDocumentsSignedUploaded,
				CAST (ISNULL(T.ClientDocumentsExpirationManagment, 0) AS decimal(5,2)) AS ClientDocumentsExpirationManagment,
                    CAST(3.75 AS decimal(5,2)) AS GoalClientDocumentsExpirationManagment,
                    CAST ((ISNULL(T.ClientDocumentsExpirationManagment, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalClientDocumentsExpirationManagment,
                    CAST(DATEPART(Year,@EndDate) AS Varchar)AS Years,
                    CAST(@StartDate as datetime) KPIStartDate,
                    CAST(@EndDate as datetime) KPIEndDate,
				@Kpitype as  KPITypeID,
				@ReportTypeID as  ReportTypeID
		   FROM UserMaster UM WITH (NOLOCK)
                  LEFT JOIN UserRoles UR WITH (NOLOCK) ON UM.UserID = UR.UserID
                  LEFT JOIN #CurrentYearCompliacnetempCount T WITH (NOLOCK) ON T.UserID = UM.UserID
             WHERE T.UserID = @UserID


		   UNION ALL

		     SELECT  DISTINCT UM.DisplayUserName,
                    CAST(T.UserID AS INT) as UserID,
				CAST (ISNULL(T.AuditPass, 0) AS decimal(5,2)) AS AuditPass,
                    CAST(70 AS decimal(5,2)) AS GoalAuditPass,
                    CAST ((ISNULL(T.AuditPass, 0) * 100 / 70) AS decimal(5,2)) AS AchievementVsGoalAuditPass,
				CAST (ISNULL(T.UpdatedI9Folder, 0) AS decimal(5,2)) AS UpdatedI9Folder,
                    CAST(3.75 AS decimal(5,2)) AS GoalUpdatedI9Folder,
                    CAST ((ISNULL(T.UpdatedI9Folder, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalUpdatedI9Folder,
				CAST (ISNULL(T.UpdatedFolderWithHealthBenefitsForm, 0) AS decimal(5,2)) AS UpdatedFolderWithHealthBenefitsForm,
                    CAST(3.75 AS decimal(5,2)) AS GoalUpdatedFolderWithHealthBenefitsForm,
                    CAST ((ISNULL(T.UpdatedFolderWithHealthBenefitsForm, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalUpdatedFolderWithHealthBenefitsForm,
				CAST (ISNULL(T.HeathInsuranceWaivers, 0) AS decimal(5,2)) AS HeathInsuranceWaivers,
                    CAST(3.75 AS decimal(5,2)) AS GoalHeathInsuranceWaivers,
                    CAST ((ISNULL(T.HeathInsuranceWaivers, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalHeathInsuranceWaivers,
				CAST (ISNULL(T.EEOCFiling, 0) AS decimal(5,2)) AS EEOCFiling,
                    CAST(3.75 AS decimal(5,2)) AS GoalEEOCFiling,
                    CAST ((ISNULL(T.EEOCFiling, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalEEOCFiling,
				CAST (ISNULL(T.ErisaCompliance, 0) AS decimal(5,2)) AS ErisaCompliance,
                    CAST(3.75 AS decimal(5,2)) AS GoalErisaCompliance,
                    CAST ((ISNULL(T.ErisaCompliance, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalErisaCompliance,
				CAST (ISNULL(T.Wotc, 0) AS decimal(5,2)) AS Wotc,
                    CAST(3.75 AS decimal(5,2)) AS GoalWotc,
                    CAST ((ISNULL(T.Wotc, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalWotc,
				CAST (ISNULL(T.ClientDocumentsSignedUploaded, 0) AS decimal(5,2)) AS ClientDocumentsSignedUploaded,
                    CAST(3.75 AS decimal(5,2)) AS GoalClientDocumentsSignedUploaded,
                    CAST ((ISNULL(T.ClientDocumentsSignedUploaded, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalClientDocumentsSignedUploaded,
				CAST (ISNULL(T.ClientDocumentsExpirationManagment, 0) AS decimal(5,2)) AS ClientDocumentsExpirationManagment,
                    CAST(3.75 AS decimal(5,2)) AS GoalClientDocumentsExpirationManagment,
                    CAST ((ISNULL(T.ClientDocumentsExpirationManagment, 0) * 100 / 3.75) AS decimal(5,2)) AS AchievementVsGoalClientDocumentsExpirationManagment,
                    CAST(DATEPART(Year,@PYearEndDate) AS Varchar)AS Years,
                    CAST(@PYearStartDate as datetime) KPIStartDate,
                    CAST(@PYearEndDate as datetime) KPIEndDate,
				@Kpitype as  KPITypeID,
				@ReportTypeID as  ReportTypeID
		   FROM UserMaster UM WITH (NOLOCK)
                  LEFT JOIN UserRoles UR WITH (NOLOCK) ON UM.UserID = UR.UserID
                  LEFT JOIN #PreYearCompliacnetempCount T WITH (NOLOCK) ON T.UserID = UM.UserID
             WHERE T.UserID = @UserID

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

