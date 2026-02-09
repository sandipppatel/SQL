/*           
Author       : Final Patel          
Created ON   : 12-01-2026          
Description  : Retrieves candidate details based on CallPurpose For Active Consultant Candidate Group      
Parameters   : @CallPurpose (INT) - Specifies the unique of CallPurpose        
      @CompanyID (INT)        
               @PageNo (INT) - The page number to retrieve (1-based index)         
               @PageSize (INT) - The number of records per page         
               @TotalCount (INT OUTPUT) - Returns the total number of rows for the query         
               @FilterType (INT) - Filter for DNC and UnSubscribedSMS:         
                   0 = No filter (default), 1 = IsDNC=0, 2 = UnSubscribedSMS=0, 3 = Both IsDNC=0 and UnSubscribedSMS=0   
*/     
CREATE PROCEDURE dbo.Beta_usp_CC_ActiveConsultant  
(  
    @CallPurpose INT,  
    @CompanyID INT,  
    @PageNo INT,  
    @PageSize INT,  
    @TotalCount INT OUTPUT,  
    @FilterType INT,  
    @FromDate DATE = NULL,  
    @ToDate DATE = NULL  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    /* -------- Pagination -------- */  
    IF @PageNo < 1 SET @PageNo = 1;  
    IF @PageSize < 1 SET @PageSize = 10;  
  
    DECLARE @Offset INT = (@PageNo - 1) * @PageSize;  
  
    /* -------- Date Normalization -------- */  
    IF @FromDate IS NOT NULL AND @ToDate IS NULL  
        SET @ToDate = CAST(GETDATE() AS DATE);  
  
    IF @FromDate IS NOT NULL AND @ToDate IS NOT NULL  
    BEGIN  
        IF DATEDIFF(DAY, @FromDate, @ToDate) > 365  
            SET @FromDate = DATEADD(DAY, -365, @ToDate);  
    END  
  
    DECLARE @EffectiveFromDate DATETIME =  
        ISNULL(CAST(@FromDate AS DATETIME), DATEADD(YEAR, -1, GETDATE()));  
  
    DECLARE @EffectiveToDate DATETIME =  
        ISNULL(DATEADD(DAY, 1, CAST(@ToDate AS DATETIME)), GETDATE());  
  
    /* -------- Business Logic -------- */  
     -- 1. Contract Ending Soon          
        IF @CallPurpose = '1'          
            BEGIN     
            -- Calculate total count         
            SELECT @TotalCount = COUNT(*)     
            FROM dbo.Selection S WITH(NOLOCK)     
                INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                INNER JOIN dbo.RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID     
                INNER JOIN dbo.CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                LEFT JOIN dbo.CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CM.CandidateID     
                INNER JOIN dbo.ClientMaster client WITH(NOLOCK) ON client.ClientID = RM.ClientID     
                INNER JOIN dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID     
                LEFT OUTER JOIN dbo.RequirementUserTxn RU WITH(NOLOCK) ON RU.RequirementID = RM.RequirementID     
                LEFT OUTER JOIN dbo.UserMaster RCuser WITH(NOLOCK) ON RCuser.UserID = RU.ResourceCoordinator     
                LEFT OUTER JOIN dbo.UserMaster AMuser WITH(NOLOCK) ON AMuser.UserID = RU.AccountManager     
                INNER JOIN dbo.OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID     
                INNER JOIN dbo.EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID     
                LEFT JOIN dbo.EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = Etxn.EmploymentOATXNID     
                INNER JOIN dbo.Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID     
                INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID     
                INNER JOIN dbo.HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK) ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID     
                LEFT OUTER JOIN (          
                    SELECT     
                    EmploymentOATXNID,     
                    EmploymentExpectedEndDate,     
                    RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank     
    FROM dbo.EmploymentEnd          
                ) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID AND a.destrank = 1     
                LEFT OUTER JOIN dbo.ContractCompletionSendMail CCSM WITH(NOLOCK) ON CCSM.CandidateID = S.CandidateID AND CCSM.RequirementID = S.RequirementID     
                LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE CCSM.RequirementID IS NULL     
                AND RM.ClientID <> 110     
                AND MS.ActionTaken = 7     
                AND OAM.HiringStatusID = 2     
                AND DATEDIFF(DAY, GETDATE(), a.EmploymentExpectedEndDate) >= 7     
                AND DATEDIFF(DAY, GETDATE(), a.EmploymentExpectedEndDate) <= 30     
                AND EPSD.EmploymentProjectStatusMasterID IN (1, 10, 11)     
                AND client.ClientAccountTypeID = 1     
                AND CP.PortalNameID NOT IN (11, 12, 17)     
                AND CM.CompanyID = @CompanyID     
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
     
            -- Paginated result         
            SELECT DISTINCT     
                Etxn.EmploymentOATXNID,     
    Emp.EmploymentID,     
                S.SelectionID,     
                S.RequirementID,     
                S.CandidateID,     
                CONCAT(CM.FirstName, ' ', CM.LastName) AS FullName,     
                CM.Email AS Email,     
                CM.Mobile AS PhoneNumber,     
                RM.RequirementCode,     
                client.ClientName,     
                JTM.JobTitleText,     
                LEFT(ISNULL(dbo.udf_StripHTML(RM.RequirementJobDescription), '--'), 150) + '...' AS JobDescription,     
                ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), CM.Email) AS CandidateName, Emp.EmploymentStartDate AS LastUpdatedDate,     
                a.EmploymentExpectedEndDate,     
                ISNULL(AMuser.UserID, 0) AS AMuserID,     
                Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                Flags.DNC AS IsDNC     
            FROM     
                dbo.Selection S WITH(NOLOCK)     
                INNER JOIN     
                dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                INNER JOIN     
                dbo.RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID     
                INNER JOIN     
                dbo.CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                LEFT JOIN     
                dbo.CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CM.CandidateID     
                INNER JOIN     
                dbo.ClientMaster client WITH(NOLOCK) ON client.ClientID = RM.ClientID     
                INNER JOIN     
                dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID     
                LEFT OUTER JOIN     
                dbo.RequirementUserTxn RU WITH(NOLOCK) ON RU.RequirementID = RM.RequirementID     
                LEFT OUTER JOIN     
                dbo.UserMaster RCuser WITH(NOLOCK) ON RCuser.UserID = RU.ResourceCoordinator     
                LEFT OUTER JOIN     
                dbo.UserMaster AMuser WITH(NOLOCK) ON AMuser.UserID = RU.AccountManager     
                INNER JOIN     
                dbo.OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID     
                INNER JOIN     
                dbo.EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID     
                LEFT JOIN     
                dbo.EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = Etxn.EmploymentOATXNID     
                INNER JOIN     
                dbo.Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID     
                INNER JOIN     
                dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID     
                INNER JOIN     
                dbo.HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK) ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID     
                LEFT OUTER JOIN (          
                    SELECT     
                    EmploymentOATXNID,     
                    EmploymentExpectedEndDate,     
                    RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank     
                FROM     
                    dbo.EmploymentEnd          
                ) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID AND a.destrank = 1     
                LEFT OUTER JOIN     
                dbo.ContractCompletionSendMail CCSM WITH(NOLOCK) ON CCSM.CandidateID = S.CandidateID AND CCSM.RequirementID = S.RequirementID     
                LEFT JOIN     
                dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE          
                    CCSM.RequirementID IS NULL     
                AND RM.ClientID <> 110     
                AND MS.ActionTaken = 7     
                AND OAM.HiringStatusID = 2     
                AND DATEDIFF(DAY, GETDATE(), a.EmploymentExpectedEndDate) >= 7     
                AND DATEDIFF(DAY, GETDATE(), a.EmploymentExpectedEndDate) <= 30     
                AND EPSD.EmploymentProjectStatusMasterID IN (1, 10, 11)     
    AND client.ClientAccountTypeID = 1     
                AND CP.PortalNameID NOT IN (11, 12, 17)     
                AND CM.CompanyID = @CompanyID     
    AND CM.ModifiedDate >= @EffectiveFromDate   
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
            ORDER BY          
                    a.EmploymentExpectedEndDate ASC         
                OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;     
        END          
           -- 2. Feedback Check-In        
   ELSE IF @CallPurpose = '2'        
   BEGIN     
            -- 1) Calculate total count (unique CandidateIDs only)         
            WITH     
                RankedSurvey     
                AS     
                (     
                    SELECT     
                        CM.CandidateID,     
                        ROW_NUMBER() OVER (        
       PARTITION BY CM.CandidateID        
       ORDER BY MAX(SR.StartDateUtc) DESC        
      ) AS rn     
                    FROM dbo.SurveyQuestionMaster SQM WITH(NOLOCK)     
                        INNER JOIN SurveySectionMaster SSM WITH(NOLOCK)     
                        ON SQM.SurveySectionMasterId = SSM.SurveySectionMasterId     
                        LEFT JOIN dbo.SurveyAnswerMaster SAM WITH(NOLOCK)     
                        ON SAM.SurveyQuestionMasterID = SQM.SurveyQuestionMasterID     
                        INNER JOIN dbo.SurveyInputTypes SIT WITH(NOLOCK)     
                        ON SIT.SurveyInputTypeID = SQM.SurveyInputTypeID     
                        INNER JOIN SurveyMaster SM WITH(NOLOCK)     
                        ON SM.SurveyMasterId = SSM.SurveyMasterID     
                        INNER JOIN SurveyTypeMaster STM WITH(NOLOCK)     
                        ON SM.SurveyTypeMasterId = STM.SurveyTypeMasterId     
                        INNER JOIN SurveyResponse SR WITH(NOLOCK)     
                        ON SR.SurveyMasterID = SM.SurveyMasterId     
                        INNER JOIN SurveySelectionTxn SST WITH(NOLOCK)     
                        ON SR.SurveyResponseId = SST.SurveyResponseId     
                        INNER JOIN Selection S WITH(NOLOCK)     
                        ON SST.SelectionID = S.SelectionID     
                        LEFT JOIN (        
      SELECT SelectionID, MIN(VendorName) AS VendorName     
                        FROM MultipleSelection MS WITH(NOLOCK)     
                            INNER JOIN ProspectiveTxn PT WITH(NOLOCK) ON MS.MultipleSelectionID = PT.MultipleSelectionID     
                            INNER JOIN ProspectiveVendor PV WITH(NOLOCK) ON PT.ProspectiveID = PV.ProspectiveID     
                            INNER JOIN VendorMaster VM WITH(NOLOCK) ON VM.VendorID = PV.VendorID     
                        GROUP BY SelectionID        
     ) MS ON S.SelectionID = MS.SelectionID     
                        INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID     
                        INNER JOIN RequirementHiringManagerTxn RHM WITH(NOLOCK) ON RM.RequirementID = RHM.RequirementID     
                        INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID = CLM.ClientID     
                        INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON RHM.ClientHiringManagerID = CHM.ClientHiringManagerID     
                        INNER JOIN CandidateMaster CM WITH(NOLOCK) ON S.CandidateID = CM.CandidateID     
                        INNER JOIN SurveyResponseTxn SRT WITH(NOLOCK)     
                        ON SRT.SurveyResponseId = SR.SurveyResponseId     
                            AND SRT.SurveyQuestionMasterId = SQM.SurveyQuestionMasterId     
                        LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK)     
                        ON CM.CandidateID = Flags.CandidateID     
                    WHERE SQM.CompanyID = 1     
                    AND STM.SurveyTypeMasterId IN (13, 14, 15)     
                        AND SM.SurveyMasterId IN (18, 19, 20)     
                        AND SAM.SurveyAnswerMasterID IS NOT NULL     
                        AND CAST(SR.StartDateUTC AS DATE) >= CAST('2025-01-01' AS DATE)     
                        AND CM.CompanyID = @CompanyID     
      AND CM.ModifiedDate >= @EffectiveFromDate    
      AND CM.ModifiedDate <  @EffectiveToDate    
                        AND     
                        (@FilterType = 0 OR     
                        (@FilterType = 1 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                        (@FilterType = 2 AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                        (@FilterType = 3 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
                    GROUP BY CM.CandidateID     
                )     
            SELECT @TotalCount = COUNT(*)     
            FROM RankedSurvey     
            WHERE rn = 1;     
     
            -- 2) Paginated result (unique CandidateIDs only)         
            ;WITH     
                RankedSurvey     
                AS     
                (     
                    SELECT     
                        CM.CandidateID,     
                        CONCAT(CM.FirstName, ' ', CM.LastName) AS FullName,     
                        CM.Email,     
                        CM.Mobile AS PhoneNumber,     
                        CLM.ClientName,     
                        CHM.ClientHiringManagerName,     
                        CHM.Email AS HiringManagerEmail,     
                        MS.VendorName,     
                        SSM.SectionName,     
                        SQM.QuestionText,     
                        SAM.AnswerText,     
                        SRT.SurveyQuestionMasterId,     
                        SRT.SurveyAnswerMasterId,     
                        SIT.SurveyInputTypeName,     
                        SM.SurveyMasterId,     
                        SRT.OtherResponse AS RepliedWithOtherText,     
                        SRT.SurveyAnswerMasterId AS SurveyAnswerMasterIds,     
                        SR.StartDateUtc AS LastUpdatedDate,     
                        SR.EndDateUtc,     
      Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                        Flags.DNC AS IsDNC,     
                        ROW_NUMBER() OVER (        
       PARTITION BY CM.CandidateID        
       ORDER BY SR.StartDateUtc DESC        
      ) AS rn     
                    FROM dbo.SurveyQuestionMaster SQM WITH(NOLOCK)     
                        INNER JOIN SurveySectionMaster SSM WITH(NOLOCK)     
                        ON SQM.SurveySectionMasterId = SSM.SurveySectionMasterId     
                        LEFT JOIN dbo.SurveyAnswerMaster SAM WITH(NOLOCK)     
                        ON SAM.SurveyQuestionMasterID = SQM.SurveyQuestionMasterID     
                        INNER JOIN dbo.SurveyInputTypes SIT WITH(NOLOCK)     
                        ON SIT.SurveyInputTypeID = SQM.SurveyInputTypeID     
                        INNER JOIN SurveyMaster SM WITH(NOLOCK)     
                        ON SM.SurveyMasterId = SSM.SurveyMasterID     
                        INNER JOIN SurveyTypeMaster STM WITH(NOLOCK)     
                        ON SM.SurveyTypeMasterId = STM.SurveyTypeMasterId     
                        INNER JOIN SurveyResponse SR WITH(NOLOCK)     
      ON SR.SurveyMasterID = SM.SurveyMasterId     
                        INNER JOIN SurveySelectionTxn SST WITH(NOLOCK)     
                        ON SR.SurveyResponseId = SST.SurveyResponseId     
                        INNER JOIN Selection S WITH(NOLOCK)     
                        ON SST.SelectionID = S.SelectionID     
                        LEFT JOIN (        
      SELECT SelectionID, MIN(VendorName) AS VendorName     
                        FROM MultipleSelection MS WITH(NOLOCK)     
                            INNER JOIN ProspectiveTxn PT WITH(NOLOCK) ON MS.MultipleSelectionID = PT.MultipleSelectionID     
                            INNER JOIN ProspectiveVendor PV WITH(NOLOCK) ON PT.ProspectiveID = PV.ProspectiveID     
                            INNER JOIN VendorMaster VM WITH(NOLOCK) ON VM.VendorID = PV.VendorID     
                        GROUP BY SelectionID        
     ) MS ON S.SelectionID = MS.SelectionID     
                        INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID     
                        INNER JOIN RequirementHiringManagerTxn RHM WITH(NOLOCK) ON RM.RequirementID = RHM.RequirementID     
                        INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID = CLM.ClientID     
                        INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON RHM.ClientHiringManagerID = CHM.ClientHiringManagerID     
                        INNER JOIN CandidateMaster CM WITH(NOLOCK) ON S.CandidateID = CM.CandidateID     
                        INNER JOIN SurveyResponseTxn SRT WITH(NOLOCK)     
                        ON SRT.SurveyResponseId = SR.SurveyResponseId     
                            AND SRT.SurveyQuestionMasterId = SQM.SurveyQuestionMasterId     
                        LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK)     
                        ON CM.CandidateID = Flags.CandidateID     
                    WHERE SQM.CompanyID = 1     
                        AND STM.SurveyTypeMasterId IN (13, 14, 15)     
                        AND SM.SurveyMasterId IN (18, 19, 20)     
                        AND SAM.SurveyAnswerMasterID IS NOT NULL     
                        AND CAST(SR.StartDateUTC AS DATE) >= CAST('2025-01-01' AS DATE)     
                        AND CM.CompanyID = @CompanyID     
      AND CM.ModifiedDate >= @EffectiveFromDate    
      AND CM.ModifiedDate <  @EffectiveToDate    
                        AND     
                        (@FilterType = 0 OR     
                        (@FilterType = 1 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                        (@FilterType = 2 AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                        (@FilterType = 3 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
                )     
            SELECT     
                CandidateID,     
                FullName,     
                Email,     
                PhoneNumber,     
                LastUpdatedDate,     
                ClientName,     
                ClientHiringManagerName,     
                HiringManagerEmail,     
                VendorName,     
                SectionName,     
                QuestionText,     
                AnswerText,     
                SurveyQuestionMasterId,     
                SurveyAnswerMasterId,     
                SurveyInputTypeName,     
                SurveyMasterId,     
                RepliedWithOtherText,     
                SurveyAnswerMasterIds,     
                EndDateUtc,     
                UnSubscribedSMS,     
                IsDNC     
            FROM RankedSurvey     
            WHERE rn = 1     
            ORDER BY LastUpdatedDate DESC        
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;     
        END        
  -- 3. Stay Interview     
  ELSE IF @CallPurpose = '3'    
  BEGIN    
   -- 1) Calculate total count (with flags and filtering)    
   WITH RankedSurvey AS (    
    SELECT DISTINCT    
     CM.CandidateID,    
     SQM.CompanyID,    
     CONCAT(CM.FirstName, ' ', CM.LastName) AS FullName,    
     CM.Email AS Email,    
     CM.Mobile AS PhoneNumber,    
     CLM.ClientName,    
     CHM.ClientHiringManagerName,    
     CHM.Email AS HiringManagerEmail,    
     MS.VendorName,    
     SSM.SectionName,    
     SQM.QuestionText,    
     SAM.AnswerText,    
     SRT.SurveyQuestionMasterId,    
     SRT.SurveyAnswerMasterId,    
     SIT.SurveyInputTypeName,    
     SM.SurveyMasterId,    
     SRT.OtherResponse AS RepliedWithOtherText,    
     SRT.SurveyAnswerMasterId AS SurveyAnswerMasterIds,    
     SR.StartDateUtc AS LastUpdatedDate,    
     SR.EndDateUtc,    
     Flags.UnSubscribedSMS,    
     Flags.DNC AS IsDNC,    
     ROW_NUMBER() OVER (    
      PARTITION BY CM.CandidateID     
      ORDER BY SR.StartDateUtc DESC    
     ) AS rn    
    FROM dbo.SurveyQuestionMaster SQM WITH(NOLOCK)    
     INNER JOIN SurveySectionMaster SSM WITH(NOLOCK)     
      ON SQM.SurveySectionMasterId = SSM.SurveySectionMasterId    
     LEFT JOIN dbo.SurveyAnswerMaster SAM WITH(NOLOCK)     
      ON SAM.SurveyQuestionMasterID = SQM.SurveyQuestionMasterID    
     INNER JOIN dbo.SurveyInputTypes SIT WITH(NOLOCK)     
      ON SIT.SurveyInputTypeID = SQM.SurveyInputTypeID    
     INNER JOIN SurveyMaster SM WITH(NOLOCK)     
      ON SM.SurveyMasterId = SSM.SurveyMasterID    
     INNER JOIN SurveyTypeMaster STM WITH(NOLOCK)     
      ON SM.SurveyTypeMasterId = STM.SurveyTypeMasterId    
     INNER JOIN SurveyResponse SR WITH(NOLOCK)     
      ON SR.SurveyMasterID = SM.SurveyMasterId    
     INNER JOIN SurveySelectionTxn SST WITH(NOLOCK)     
      ON SR.SurveyResponseId = SST.SurveyResponseId    
     INNER JOIN Selection S WITH(NOLOCK)     
      ON SST.SelectionID = S.SelectionID    
     LEFT JOIN (    
      SELECT DISTINCT SelectionID, VendorName, MS.MultipleSelectionID    
      FROM MultipleSelection MS WITH(NOLOCK)    
       INNER JOIN ProspectiveTxn PT WITH(NOLOCK) ON MS.MultipleSelectionID = PT.MultipleSelectionID    
       INNER JOIN ProspectiveVendor PV WITH(NOLOCK) ON PT.ProspectiveID = PV.ProspectiveID    
       INNER JOIN VendorMaster VM WITH(NOLOCK) ON VM.VendorID = PV.VendorID    
     ) MS ON S.SelectionID = MS.SelectionID    
     INNER JOIN RequirementMaster RM WITH(NOLOCK)     
      ON RM.RequirementID = S.RequirementID    
     INNER JOIN RequirementHiringManagerTxn RHM WITH(NOLOCK)     
      ON RM.RequirementID = RHM.RequirementID    
     INNER JOIN ClientMaster CLM WITH(NOLOCK)     
      ON RM.ClientID = CLM.ClientID    
     INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK)     
      ON RHM.ClientHiringManagerID = CHM.ClientHiringManagerID    
     INNER JOIN CandidateMaster CM WITH(NOLOCK)     
      ON S.CandidateID = CM.CandidateID    
     INNER JOIN SurveyResponseTxn SRT WITH(NOLOCK)    
      ON SRT.SurveyResponseId = SR.SurveyResponseId    
      AND SRT.SurveyQuestionMasterId = SQM.SurveyQuestionMasterId    
     LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK)    
      ON CM.CandidateID = Flags.CandidateID    
    WHERE SQM.CompanyID = 1    
     AND STM.SurveyTypeMasterId IN (13, 14, 15)                    -- Updated types    
     AND SM.SurveyMasterId IN (18, 19, 20)                         -- Updated masters    
     AND SAM.SurveyAnswerMasterID IS NOT NULL    
     AND SRT.OtherResponse LIKE 'wellness or stay interviews '     -- New key filter    
     AND CAST(SR.StartDateUTC AS DATE) >= CAST('2025-01-01' AS DATE)    
     AND CM.CompanyID = @CompanyID    
     AND CM.ModifiedDate >= @EffectiveFromDate    
     AND CM.ModifiedDate <  @EffectiveToDate                            -- Kept as requested    
     AND (    
      @FilterType = 0     
      OR (@FilterType = 1 AND (Flags.DNC IS NULL OR Flags.DNC = 0))    
      OR (@FilterType = 2 AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0))    
      OR (@FilterType = 3 AND (Flags.DNC IS NULL OR Flags.DNC = 0)     
             AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0))    
     )    
   )    
   SELECT @TotalCount = COUNT(*)     
   FROM RankedSurvey     
   WHERE rn = 1;    
    
   -- 2) Paginated results    
   WITH RankedSurvey AS (    
    -- Same CTE as above    
    SELECT DISTINCT    
     CM.CandidateID,    
     SQM.CompanyID,    
     CONCAT(CM.FirstName, ' ', CM.LastName) AS FullName,    
     CM.Email AS Email,    
     CM.Mobile AS PhoneNumber,    
     CLM.ClientName,    
     CHM.ClientHiringManagerName,    
     CHM.Email AS HiringManagerEmail,    
     MS.VendorName,    
     SSM.SectionName,    
     SQM.QuestionText,    
     SAM.AnswerText,    
     SRT.SurveyQuestionMasterId,    
     SRT.SurveyAnswerMasterId,    
     SIT.SurveyInputTypeName,    
     SM.SurveyMasterId,    
     SRT.OtherResponse AS RepliedWithOtherText,    
     SRT.SurveyAnswerMasterId AS SurveyAnswerMasterIds,    
     SR.StartDateUtc AS LastUpdatedDate,    
     SR.EndDateUtc,    
     Flags.UnSubscribedSMS,    
     Flags.DNC AS IsDNC,    
     ROW_NUMBER() OVER (    
      PARTITION BY CM.CandidateID     
      ORDER BY SR.StartDateUtc DESC    
     ) AS rn    
    FROM dbo.SurveyQuestionMaster SQM WITH(NOLOCK)    
     INNER JOIN SurveySectionMaster SSM WITH(NOLOCK)     
      ON SQM.SurveySectionMasterId = SSM.SurveySectionMasterId    
     LEFT JOIN dbo.SurveyAnswerMaster SAM WITH(NOLOCK)     
      ON SAM.SurveyQuestionMasterID = SQM.SurveyQuestionMasterID    
     INNER JOIN dbo.SurveyInputTypes SIT WITH(NOLOCK)     
      ON SIT.SurveyInputTypeID = SQM.SurveyInputTypeID    
     INNER JOIN SurveyMaster SM WITH(NOLOCK)     
      ON SM.SurveyMasterId = SSM.SurveyMasterID    
     INNER JOIN SurveyTypeMaster STM WITH(NOLOCK)     
      ON SM.SurveyTypeMasterId = STM.SurveyTypeMasterId    
     INNER JOIN SurveyResponse SR WITH(NOLOCK)     
      ON SR.SurveyMasterID = SM.SurveyMasterId    
     INNER JOIN SurveySelectionTxn SST WITH(NOLOCK)     
      ON SR.SurveyResponseId = SST.SurveyResponseId    
     INNER JOIN Selection S WITH(NOLOCK)     
      ON SST.SelectionID = S.SelectionID    
     LEFT JOIN (    
      SELECT DISTINCT SelectionID, VendorName, MS.MultipleSelectionID    
      FROM MultipleSelection MS WITH(NOLOCK)    
       INNER JOIN ProspectiveTxn PT WITH(NOLOCK) ON MS.MultipleSelectionID = PT.MultipleSelectionID    
       INNER JOIN ProspectiveVendor PV WITH(NOLOCK) ON PT.ProspectiveID = PV.ProspectiveID    
       INNER JOIN VendorMaster VM WITH(NOLOCK) ON VM.VendorID = PV.VendorID    
     ) MS ON S.SelectionID = MS.SelectionID    
     INNER JOIN RequirementMaster RM WITH(NOLOCK)     
      ON RM.RequirementID = S.RequirementID    
     INNER JOIN RequirementHiringManagerTxn RHM WITH(NOLOCK)     
      ON RM.RequirementID = RHM.RequirementID    
     INNER JOIN ClientMaster CLM WITH(NOLOCK)     
      ON RM.ClientID = CLM.ClientID    
     INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK)     
      ON RHM.ClientHiringManagerID = CHM.ClientHiringManagerID    
     INNER JOIN CandidateMaster CM WITH(NOLOCK)     
      ON S.CandidateID = CM.CandidateID    
     INNER JOIN SurveyResponseTxn SRT WITH(NOLOCK)    
      ON SRT.SurveyResponseId = SR.SurveyResponseId    
      AND SRT.SurveyQuestionMasterId = SQM.SurveyQuestionMasterId    
     LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK)    
      ON CM.CandidateID = Flags.CandidateID    
    WHERE SQM.CompanyID = 1    
     AND STM.SurveyTypeMasterId IN (13, 14, 15)    
     AND SM.SurveyMasterId IN (18, 19, 20)    
     AND SAM.SurveyAnswerMasterID IS NOT NULL    
     AND SRT.OtherResponse LIKE 'wellness or stay interviews '    
     AND CAST(SR.StartDateUTC AS DATE) >= CAST('2025-01-01' AS DATE)    
     AND CM.CompanyID = @CompanyID    
     AND CM.ModifiedDate >= @EffectiveFromDate    
     AND CM.ModifiedDate <  @EffectiveToDate    
     AND (    
      @FilterType = 0     
      OR (@FilterType = 1 AND (Flags.DNC IS NULL OR Flags.DNC = 0))    
      OR (@FilterType = 2 AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0))    
      OR (@FilterType = 3 AND (Flags.DNC IS NULL OR Flags.DNC = 0)     
             AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0))    
     )    
   )    
   SELECT    
    CandidateID,    
    FullName,    
    Email,    
    PhoneNumber,    
    LastUpdatedDate,    
    ClientName,    
    ClientHiringManagerName,    
    HiringManagerEmail,    
    VendorName,    
    SectionName,    
    QuestionText,    
    AnswerText,    
    SurveyQuestionMasterId,    
    SurveyAnswerMasterId,    
    SurveyInputTypeName,    
    SurveyMasterId,    
    RepliedWithOtherText,    
    SurveyAnswerMasterIds,    
    EndDateUtc,    
    UnSubscribedSMS,    
    IsDNC    
   FROM RankedSurvey    
   WHERE rn = 1    
   ORDER BY LastUpdatedDate DESC    
   OFFSET @Offset ROWS     
   FETCH NEXT @PageSize ROWS ONLY;    
  END    
           -- 4. Client Extension Update        
   ELSE IF @CallPurpose = '4'        
   BEGIN     
            -- Calculate total count        
            SELECT @TotalCount = COUNT(*)     
            FROM dbo.Selection S WITH(NOLOCK)     
                INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                INNER JOIN dbo.RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID     
                INNER JOIN dbo.CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                LEFT JOIN dbo.CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CM.CandidateID     
                INNER JOIN dbo.ClientMaster client WITH(NOLOCK) ON client.ClientID = RM.ClientID     
                INNER JOIN dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID     
                LEFT OUTER JOIN dbo.RequirementUserTxn RU WITH(NOLOCK) ON RU.RequirementID = RM.RequirementID     
                LEFT OUTER JOIN dbo.UserMaster RCuser WITH(NOLOCK) ON RCuser.UserID = RU.ResourceCoordinator     
                LEFT OUTER JOIN dbo.UserMaster AMuser WITH(NOLOCK) ON AMuser.UserID = RU.AccountManager     
                INNER JOIN dbo.OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID     
                INNER JOIN dbo.EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID     
                LEFT JOIN dbo.EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = Etxn.EmploymentOATXNID     
                INNER JOIN dbo.Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID     
                INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID     
                INNER JOIN dbo.HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK) ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID     
                LEFT OUTER JOIN (        
     SELECT     
                    EmploymentOATXNID,     
                    EmploymentExpectedEndDate,     
                    RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank     
                FROM dbo.EmploymentEnd        
    ) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID AND a.destrank = 1     
                LEFT OUTER JOIN dbo.ContractCompletionSendMail CCSM WITH(NOLOCK) ON CCSM.CandidateID = S.CandidateID AND CCSM.RequirementID = S.RequirementID     
                LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE CCSM.RequirementID IS NULL     
                AND RM.ClientID <> 110     
    AND MS.ActionTaken = 7     
                AND OAM.HiringStatusID = 2     
                AND EPSD.EmploymentProjectStatusMasterID IN (1)     
                AND client.ClientAccountTypeID = 1     
                AND CP.PortalNameID NOT IN (11, 12, 17)     
                AND Emp.IsExtensionReceived = 1     
                AND CAST(Emp.ExtensionReceivedOn AS DATE) >= CAST('2025-01-01' AS DATE)     
                AND CM.CompanyID = @CompanyID     
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)));     
     
            -- Paginated result        
            SELECT     
                Etxn.EmploymentOATXNID,     
                Emp.EmploymentID,     
                S.SelectionID,     
                S.RequirementID,     
                S.CandidateID,     
                CONCAT(CM.FirstName, ' ', CM.LastName) AS FullName,     
                CM.Email AS Email,     
                CM.Mobile AS PhoneNumber,     
                RM.RequirementCode,     
                client.ClientName,     
                JTM.JobTitleText,     
                LEFT(ISNULL(dbo.udf_StripHTML(RM.RequirementJobDescription), '--'), 150) + '...' AS JobDescription,     
                ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), CM.Email) AS CandidateName,     
                Emp.EmploymentStartDate AS LastUpdatedDate,     
                a.EmploymentExpectedEndDate,     
                ISNULL(AMuser.UserID, 0) AS AMuserID,     
                Emp.IsExtensionReceived,     
                Emp.ExtensionReceivedOn,     
                Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                Flags.DNC AS IsDNC     
            FROM     
                dbo.Selection S WITH(NOLOCK)     
                INNER JOIN     
                dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                INNER JOIN     
                dbo.RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID     
                INNER JOIN     
                dbo.CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                LEFT JOIN     
                dbo.CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CM.CandidateID     
                INNER JOIN     
                dbo.ClientMaster client WITH(NOLOCK) ON client.ClientID = RM.ClientID     
                INNER JOIN     
                dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID     
                LEFT OUTER JOIN     
                dbo.RequirementUserTxn RU WITH(NOLOCK) ON RU.RequirementID = RM.RequirementID     
                LEFT OUTER JOIN     
                dbo.UserMaster RCuser WITH(NOLOCK) ON RCuser.UserID = RU.ResourceCoordinator     
                LEFT OUTER JOIN     
                dbo.UserMaster AMuser WITH(NOLOCK) ON AMuser.UserID = RU.AccountManager     
                INNER JOIN     
                dbo.OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID     
                INNER JOIN     
                dbo.EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID     
                LEFT JOIN     
                dbo.EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = Etxn.EmploymentOATXNID     
                INNER JOIN     
                dbo.Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID     
                INNER JOIN     
                dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID     
                INNER JOIN     
                dbo.HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK) ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID     
                LEFT OUTER JOIN (        
     SELECT     
                    EmploymentOATXNID,     
                    EmploymentExpectedEndDate,     
                    RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank     
                FROM     
                    dbo.EmploymentEnd        
    ) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID AND a.destrank = 1     
                LEFT OUTER JOIN     
                dbo.ContractCompletionSendMail CCSM WITH(NOLOCK) ON CCSM.CandidateID = S.CandidateID AND CCSM.RequirementID = S.RequirementID     
                LEFT JOIN     
                dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE        
     CCSM.RequirementID IS NULL     
                AND RM.ClientID <> 110     
                AND MS.ActionTaken = 7     
                AND OAM.HiringStatusID = 2     
                AND EPSD.EmploymentProjectStatusMasterID IN (1)     
                AND client.ClientAccountTypeID = 1     
                AND CP.PortalNameID NOT IN (11, 12, 17)     
                AND Emp.IsExtensionReceived = 1     
                AND CAST(Emp.ExtensionReceivedOn AS DATE) >= CAST('2025-01-01' AS DATE)     
                AND CM.CompanyID = @CompanyID     
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
            ORDER BY        
     a.EmploymentExpectedEndDate ASC        
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;     
        END        
        
   -- 6. No Time Logged in Last 7 Days        
   ELSE IF @CallPurpose = '6'        
   BEGIN     
            -- 1) Calculate total count (unique CandidateIDs using same logic)       
            ;WITH     
                CandidateRows     
                AS     
                (     
                    SELECT     
                        CMM.CandidateID     
      FROM dbo.CandidateMaster CMM WITH(NOLOCK)     
                        INNER JOIN dbo.Selection S WITH(NOLOCK) ON CMM.CandidateID = S.CandidateID     
                        INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                        INNER JOIN dbo.RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID     
                        LEFT OUTER JOIN dbo.RequirementUserTxn RU WITH(NOLOCK) ON RU.RequirementID = RM.RequirementID     
                        LEFT OUTER JOIN dbo.UserMaster RCuser WITH(NOLOCK) ON RCuser.UserID = RU.ResourceCoordinator     
                        LEFT OUTER JOIN dbo.UserMaster AMuser WITH(NOLOCK) ON AMuser.UserID = RU.AccountManager     
                        INNER JOIN dbo.OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID     
                        INNER JOIN dbo.EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID     
                        LEFT JOIN dbo.EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = Etxn.EmploymentOATXNID     
                        INNER JOIN dbo.Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID     
                        INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID     
                        INNER JOIN dbo.HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK) ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID     
                        LEFT OUTER JOIN (        
      SELECT EmploymentOATXNID, EmploymentExpectedEndDate,     
                            RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank                          FROM dbo.EmploymentEnd        
     ) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID AND a.destrank = 1     
                        LEFT OUTER JOIN dbo.ContractCompletionSendMail CCSM WITH(NOLOCK) ON CCSM.CandidateID = S.CandidateID AND CCSM.RequirementID = S.RequirementID     
                        INNER JOIN dbo.EmploymentMaster EMM WITH(NOLOCK) ON CMM.CandidateID = EMM.CandidateID     
                        LEFT JOIN dbo.QBTimesheet QB WITH(NOLOCK) ON QB.EmploymentMasterID = EMM.EmploymentMasterID     
                        LEFT JOIN dbo.QBTimesheetWorkedHours QH WITH(NOLOCK) ON QB.QBTimesheetID = QH.QBTimesheetID AND QH.IsDeleted = 0     
                        LEFT JOIN dbo.FinanceClientMaster CM WITH(NOLOCK) ON CM.FinanceClientID = QB.ClientID     
                        LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CMM.CandidateID = Flags.CandidateID     
                    WHERE        
      (        
       NOT EXISTS (        
        SELECT 1     
                        FROM dbo.QBTimesheetWorkedHours QH2 WITH(NOLOCK)     
                            INNER JOIN dbo.QBTimesheet QB2 WITH(NOLOCK) ON QH2.QBTimesheetID = QB2.QBTimesheetID     
                            INNER JOIN dbo.EmploymentMaster EM2 WITH(NOLOCK) ON QB2.EmploymentMasterID = EM2.EmploymentMasterID     
                        WHERE EM2.CandidateID = CMM.CandidateID     
                            AND QH2.IsDeleted = 0     
                            AND QH2.QBTDated >= DATEADD(DAY, -7, GETDATE())        
       )     
                        AND QH.QBTDated IS NOT NULL        
      )     
                        AND CCSM.RequirementID IS NULL     
                        AND RM.ClientID <> 110     
                        AND MS.ActionTaken = 7     
                        AND OAM.HiringStatusID = 2     
                        AND EPSD.EmploymentProjectStatusMasterID IN (1)     
                        AND CMM.CompanyID = @CompanyID     
      AND CM.ModifiedDate >= @EffectiveFromDate    
      AND CM.ModifiedDate <  @EffectiveToDate    
                        AND     
                        (@FilterType = 0 OR     
                        (@FilterType = 1 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                        (@FilterType = 2 AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                        (@FilterType = 3 AND     
      (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
                )     
            SELECT @TotalCount = COUNT(DISTINCT CandidateID)     
            FROM CandidateRows;     
     
            -- 2) Paginated result (pick single latest QH row per CandidateID)       
            ;WITH     
                RankedCandidates     
                AS     
                (     
                    SELECT     
                        CMM.CandidateID,     
                        REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS FullName,     
                        CM.ClientName,     
                        CMM.Email AS Email,     
                        CMM.Mobile AS PhoneNumber,     
                        ISNULL(QB.QBTimesheetID, 0) AS QBTimesheetID,     
                        QH.QBTDated AS LastUpdatedDate,     
                        QB.CreatedDate,     
                        Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                        Flags.DNC AS IsDNC,     
                        ROW_NUMBER() OVER (PARTITION BY CMM.CandidateID ORDER BY QH.QBTDated DESC) AS rn     
      FROM dbo.CandidateMaster CMM WITH(NOLOCK)     
                        INNER JOIN dbo.Selection S WITH(NOLOCK) ON CMM.CandidateID = S.CandidateID     
                        INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                        INNER JOIN dbo.RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID     
                        LEFT OUTER JOIN dbo.RequirementUserTxn RU WITH(NOLOCK) ON RU.RequirementID = RM.RequirementID     
                        LEFT OUTER JOIN dbo.UserMaster RCuser WITH(NOLOCK) ON RCuser.UserID = RU.ResourceCoordinator     
                        LEFT OUTER JOIN dbo.UserMaster AMuser WITH(NOLOCK) ON AMuser.UserID = RU.AccountManager     
                        INNER JOIN dbo.OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID     
                        INNER JOIN dbo.EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID     
                        LEFT JOIN dbo.EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = Etxn.EmploymentOATXNID     
                        INNER JOIN dbo.Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID     
                        INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID     
                        INNER JOIN dbo.HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK) ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID     
                        LEFT OUTER JOIN (        
      SELECT EmploymentOATXNID, EmploymentExpectedEndDate,     
                            RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank     
                        FROM dbo.EmploymentEnd        
     ) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID AND a.destrank = 1     
                        LEFT OUTER JOIN dbo.ContractCompletionSendMail CCSM WITH(NOLOCK) ON CCSM.CandidateID = S.CandidateID AND CCSM.RequirementID = S.RequirementID     
                        INNER JOIN dbo.EmploymentMaster EMM WITH(NOLOCK) ON CMM.CandidateID = EMM.CandidateID     
                        LEFT JOIN dbo.QBTimesheet QB WITH(NOLOCK) ON QB.EmploymentMasterID = EMM.EmploymentMasterID     
                        LEFT JOIN dbo.QBTimesheetWorkedHours QH WITH(NOLOCK) ON QB.QBTimesheetID = QH.QBTimesheetID AND QH.IsDeleted = 0     
                        LEFT JOIN dbo.FinanceClientMaster CM WITH(NOLOCK) ON CM.FinanceClientID = QB.ClientID     
                       LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CMM.CandidateID = Flags.CandidateID     
                    WHERE        
      (        
       NOT EXISTS (        
        SELECT 1     
                        FROM dbo.QBTimesheetWorkedHours QH2 WITH(NOLOCK)     
                            INNER JOIN dbo.QBTimesheet QB2 WITH(NOLOCK) ON QH2.QBTimesheetID = QB2.QBTimesheetID     
                            INNER JOIN dbo.EmploymentMaster EM2 WITH(NOLOCK) ON QB2.EmploymentMasterID = EM2.EmploymentMasterID     
                        WHERE EM2.CandidateID = CMM.CandidateID     
                            AND QH2.IsDeleted = 0     
                            AND QH2.QBTDated >= DATEADD(DAY, -7, GETDATE())        
       )     
                        AND QH.QBTDated IS NOT NULL        
      )     
                        AND CCSM.RequirementID IS NULL     
                        AND RM.ClientID <> 110     
                        AND MS.ActionTaken = 7     
                        AND OAM.HiringStatusID = 2     
                        AND EPSD.EmploymentProjectStatusMasterID IN (1)     
                        AND CMM.CompanyID = @CompanyID     
      AND CM.ModifiedDate >= @EffectiveFromDate    
      AND CM.ModifiedDate <  @EffectiveToDate    
                        AND     
                        (@FilterType = 0 OR     
                        (@FilterType = 1 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                        (@FilterType = 2 AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                        (@FilterType = 3 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
                )     
     
     
            SELECT     
                CandidateID,     
                FullName,     
                ClientName,     
                Email,     
                PhoneNumber,     
                QBTimesheetID,     
                LastUpdatedDate,     
                CreatedDate,     
                UnSubscribedSMS,     
                IsDNC     
            FROM RankedCandidates     
            WHERE rn = 1     
            ORDER BY LastUpdatedDate DESC        
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;     
        END   
END

GO

