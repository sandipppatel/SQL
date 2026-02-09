  
CREATE PROCEDURE [dbo].[Beta_usp_CandidateMatches_Count]  
/*  
    ======================================================================================  
    Author      : Haresh Kyada  
    Created On  : 22-Oct-2018  
    Last Updated: 21-Aug-2025  
    Updated By  : Haresh Kyada  
    Description : Returns assessment and candidate status counts for a given requirement.  
                  Applies RangamWorks Group policy for role-based filtering.  
  
    Parameters  :  
        @RequirementID   INT       -- Requirement identifier  
        @Search          VARCHAR   -- Free text search term  
        @FilterBy        BIT       -- Used to filter candidates (1=submitted, NULL=all)  
        @CompanyID       TINYINT   -- Company identifier  
        @UserID          INT       -- Logged-in user ID (used for permission checks)  
  
    Example Usage:  
        EXEC [dbo].[Beta_usp_CandidateMatches_Count]   
            @RequirementID = 46103,   
            @Search = NULL,   
            @FilterBy = 1,   
            @CompanyID = 1,   
            @UserID = 1  
  
    Notes       :  
        - Applies different logic based on whether user belongs to 'RangamWorks-Groups'.  
        - Uses CONTAINS for full-text search on candidate and resume fields.  
        - Supports pipeline status and matching parameter checks.  
    ======================================================================================  
 Chnage history     
1) Sunil Jadhav     24 sept 2025         Adeed Rag Count in asssesment Count     
*/  
  
    @RequirementID INT = NULL,  
    @Search VARCHAR(1000) = '""',  
    @FilterBy BIT = NULL,  
    @CompanyID TINYINT = NULL,  
    @UserID INT = NULL  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
  
        DECLARE @PermissionID INT;  
  
        -- Get Permission ID  
        SELECT @PermissionID = PermissionID  
        FROM UserPermission WITH (NOLOCK)  
        WHERE UserID = @UserID  
          AND PermissionID = (  
              SELECT KeyValue  
              FROM AppConfig WITH (NOLOCK)  
              WHERE KeyText = 'RangamWorks-Groups'  
          );  
  
        SET @PermissionID = ISNULL(@PermissionID, 0);  
  
        -- Normalize search and filter parameters  
        IF @Search = '' OR @Search IS NULL SET @Search = '""';  
        IF @FilterBy = 0 SET @FilterBy = NULL;  
  
        -- TEMP CTE: Candidate data filtered by Requirement and Permission  
        ;WITH tmp AS (  
            SELECT   
                S.RequirementID,  
                SS.ActionID,  
                SM.SubmissionStatus,  
                CCT.CandidateID,  
                CCT.RequirementID AS cctRequirementID,  
                Submitted.IsSubmitted,  
                ResumeStatus = ISNULL(INS.ResumeStatus, 4),  
                SM.SubmissionID  
            FROM SingleSelection SS WITH (NOLOCK)  
            INNER JOIN MultipleSelection MS WITH (NOLOCK)  
                ON MS.SelectionID = SS.SelectionID AND SS.ActionID = MS.ActionTaken  
            INNER JOIN Selection S WITH (NOLOCK)  
                ON S.SelectionID = SS.SelectionID  
            INNER JOIN CandidateMaster CM WITH (NOLOCK)  
                ON CM.CandidateID = S.CandidateID  
            INNER JOIN ActionMaster AM WITH (NOLOCK)  
                ON SS.ActionID = AM.ActionID  
            LEFT JOIN UserMaster UM WITH (NOLOCK)  
                ON UM.UserID = MS.UserID  
            LEFT JOIN CandidateResume CR WITH (NOLOCK)  
                ON CR.CandidateID = CM.CandidateID  
            LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK)  
                ON sTxn.MultipleSelectionID = MS.MultipleSelectionID  
            LEFT JOIN SubmissionMaster SM WITH (NOLOCK)  
                ON SM.SubmissionID = sTxn.SubmissionID  
            LEFT JOIN (  
                SELECT SelectionID, MAX(IntensityDetailID) AS IntensityDetailID  
                FROM IntensityDetailSelection WITH (NOLOCK)  
                GROUP BY SelectionID  
            ) AS Reviews  
                ON Reviews.SelectionID = S.SelectionID  
            LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK)  
                ON INS.IntensityDetailID = Reviews.IntensityDetailID  
            LEFT JOIN (  
                SELECT DISTINCT CandidateID, RequirementID  
                FROM CandidateCallConversationTxn CC WITH (NOLOCK)  
                WHERE CC.RequirementID = @RequirementID  
            ) AS CCT  
                ON S.RequirementID = CCT.RequirementID AND CCT.CandidateID = S.CandidateID  
            LEFT JOIN (  
                SELECT MIN(Sinner.CandidateID) AS IsSubmitted, Sinner.CandidateID  
                FROM MultipleSelection MS WITH (NOLOCK)  
                INNER JOIN Selection Sinner WITH (NOLOCK)  
                    ON Sinner.SelectionID = MS.SelectionID  
                INNER JOIN SubmissionTXN ST WITH (NOLOCK)  
                    ON ST.MultipleSelectionID = MS.MultipleSelectionID  
                INNER JOIN SubmissionMaster SM WITH (NOLOCK)  
                    ON SM.SubmissionID = ST.SubmissionID  
                INNER JOIN (  
                    SELECT SelectionID, CandidateID  
                    FROM Selection SSub WITH (NOLOCK)  
                    WHERE SSub.RequirementID = @RequirementID  
                ) AS SSub  
                    ON SSub.CandidateID = Sinner.CandidateID  
                WHERE MS.ActionTaken = 3   
                  AND SM.SubmissionStatus = 2   
                  AND MS.ActionTakenDate < GETDATE()  
                GROUP BY Sinner.CandidateID  
            ) AS Submitted  
                ON Submitted.CandidateID = S.CandidateID  
            WHERE   
                S.RequirementID = @RequirementID  
                AND S.CompanyID = @CompanyID  
                AND (  
                    (@PermissionID = 0 AND NOT EXISTS (  
                        SELECT 1   
                        FROM CandidateRangamworksTxn CR WITH (NOLOCK)  
                        WHERE CR.CandidateID = S.CandidateID  
                          AND CR.CompanyID = S.CompanyID  
                    ))  
                    OR  
                    (@PermissionID > 0 AND EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = S.CandidateID        
              AND cr.CompanyID = S.CompanyID        
        ))  
                )  
                AND (  
                    (@Search <> '""' AND (  
                        CONTAINS((CM.FirstName, CM.LastName, CM.Email, CM.Home, CM.Work, CM.Mobile), @Search)  
                        OR EXISTS (  
                            SELECT 1  
                            FROM CandidateResume CR WITH (NOLOCK)  
                            LEFT JOIN ResumeSkills RS WITH (NOLOCK)  
                                ON RS.ResumeID = CR.ResumeID  
                            LEFT JOIN SkillDetail SD WITH (NOLOCK)  
                                ON SD.SkillsID = RS.SkillsID  
                            LEFT JOIN SkillMaster SM WITH (NOLOCK)  
                                ON SM.SkillID = SD.SkillID  
                            WHERE CONTAINS(SkillName, @Search)  
                              AND CR.CandidateID = CM.CandidateID  
                        )  
                        OR CONTAINS(DisplayUserName, @Search)  
                        OR CONTAINS(CR.ResumeContent, @Search)  
                    ))  
                    OR @Search = '""'  
                )  
        ),  
        temp AS (  
            SELECT   
                ISNULL(RequirementID, 0) AS RequirementID,  
                (    
                     COUNT(CASE WHEN ActionID = 1 THEN ActionID END)  
      +    
                     ISNULL((    
                         SELECT COUNT(CM.CandidateID)    
                         FROM CandidateMaster CM WITH (NOLOCK)        
                         INNER JOIN ResumeMatchRAGLog RMG WITH (NOLOCK)     
                             ON CM.CandidateID = RMG.CandidateID         
                         INNER JOIN RequirementMaster RM WITH (NOLOCK)     
                             ON RM.RequirementID = RMG.RequirementID            
                         WHERE RM.RequirementID = @RequirementID        
                           AND RMG.Score >= 0.7       
                           AND RM.CompanyID = @CompanyID   
         AND (  
                    (@PermissionID = 0 AND NOT EXISTS (  
                        SELECT 1   
                        FROM CandidateRangamworksTxn CR WITH (NOLOCK)  
                        WHERE CR.CandidateID = CM.CandidateID  
                          AND CR.CompanyID = CM.CompanyID  
                    ))  
                    OR  
                    (@PermissionID > 0 AND EXISTS (        
							SELECT 1         
							FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
							WHERE cr.CandidateID = CM.CandidateID        
							  AND cr.CompanyID = CM.CompanyID        
						))  
                )  
                     ), 0)    
                             ) AS 'Assessment',  
                COUNT(CASE WHEN ActionID = 2 OR (ResumeStatus = 4 AND SubmissionID IS NOT NULL) THEN 1 END) AS Prospective,  
                COUNT(CASE WHEN ActionID = 3 AND SubmissionStatus = 2 THEN 1 END) AS Submission,  
                COUNT(CASE WHEN ActionID = 3 AND SubmissionStatus = 1 AND ResumeStatus <> 4 THEN 1 END) AS ReadyToSubmit,  
                COUNT(CASE WHEN ActionID = 4 THEN 1 END) AS Shortlisted,  
                COUNT(CASE WHEN ActionID = 5 THEN 1 END) AS Interview,  
                COUNT(CASE WHEN ActionID = 6 THEN 1 END) AS OfferReceived,  
                COUNT(CASE WHEN ActionID = 7 THEN 1 END) AS OfferAccepted,  
                COUNT(CASE WHEN ActionID = 8 THEN 1 END) AS NotSubmitted,  
                COUNT(CASE WHEN ActionID = 9 THEN 1 END) AS Rejected,  
                COUNT(CASE WHEN ActionID = 10 THEN 1 END) AS Withdraw,  
                COUNT(CASE WHEN ActionID = 1 AND CandidateID IS NOT NULL AND cctRequirementID IS NOT NULL THEN 1 END) AS CallCount  
            FROM tmp  
            WHERE ISNULL(IsSubmitted, 0) >= CASE WHEN @FilterBy IS NOT NULL THEN IsSubmitted ELSE 0 END  
            GROUP BY RequirementID  
        )  
  
        -- Final SELECT: Combine requirement, job, and count information  
        SELECT   
            RM.RequirementID,  
            RM.RequirementCode,  
            ISNULL(RM.PositionsOpened, 0) AS PositionsOpened,  
            ISNULL(RM.Slots, 0) AS Slots,  
            CM.ClientName,  
            BillRateFromClient = NULLIF(CONVERT(VARCHAR, RR.BillRateFromClient) + '/' + PT.PayRateTypeText, ''),  
            JM.JobTitleText,  
            JM.JobTitleID,  
            AM.ZIPCode,  
            AM.BaseAddress,  
            ISNULL(tt.Submission, 0) AS ActualSubmission,  
            StatusM.StatusName,  
            RM.ClientID,  
            RUT.IsTLApproved,  
            IsPipeline = ISNULL((  
                SELECT TOP 1 IsActive  
                FROM RequirementPipelineTxn RPT  
                WHERE RPT.PipeLinedRequirementID = @RequirementID  
                ORDER BY CreatedDate DESC  
            ), 0),  
            Assessment = ISNULL(tt.Assessment, 0),  
            Prospective = ISNULL(tt.Prospective, 0),  
            Submitted = STR(ISNULL(tt.Submission, 0)) + '/' + STR(ISNULL(tt.ReadyToSubmit, 0)),  
            ReadyToSubmit = ISNULL(tt.ReadyToSubmit, 0),  
            Shortlisted = ISNULL(tt.Shortlisted, 0),  
            Interview = ISNULL(tt.Interview, 0),  
            OfferReceived = ISNULL(tt.OfferReceived, 0),  
            OfferAccepted = ISNULL(tt.OfferAccepted, 0),  
            NotSubmitted = ISNULL(tt.NotSubmitted, 0),  
            Rejected = ISNULL(tt.Rejected, 0),  
            Withdraw = ISNULL(tt.Withdraw, 0),  
            CallCount = ISNULL(tt.CallCount, 0),  
            WithoutRegisteredTotal = (  
                SELECT COUNT(1)  
                FROM RCICandidate RCC WITH (NOLOCK)  
                INNER JOIN RCICandidateTxn RTxn WITH (NOLOCK)  
 ON RCC.RCICandidateID = RTxn.RCICandidateID  
                WHERE RTxn.RequirementID = RM.RequirementID       
            ),  
            JT.JobTypeID,  
            ISNULL(CUR.CurrencySymbol, '$') AS CurrencySymbol,  
            CUR.CountryID,  
            IsMatchingParameters = CASE WHEN JFM.RequirementID IS NOT NULL THEN 1 ELSE 0 END  
        FROM temp TT  
        RIGHT JOIN RequirementMaster RM WITH (NOLOCK)  
            ON RM.RequirementID = TT.RequirementID  
        INNER JOIN ClientMaster CM WITH (NOLOCK)  
            ON CM.ClientID = RM.ClientID  
        INNER JOIN RequirementStatusTxn RSTXN WITH (NOLOCK)  
            ON RSTXN.RequirementID = RM.RequirementID  
        INNER JOIN StatusMaster StatusM WITH (NOLOCK)  
            ON StatusM.StatusID = RSTXN.StatusID  
        INNER JOIN JobTitleMaster JM WITH (NOLOCK)  
            ON JM.JobTitleID = RM.JobTitleID  
        LEFT JOIN RequirementLocation RL WITH (NOLOCK)  
            ON RM.RequirementID = RL.RequirementID  
        LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK)  
            ON RL.AddressID = AM.AddressID  
        LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK)  
            ON RUT.RequirementID = RM.RequirementID  
        LEFT JOIN RequirementRate RR WITH (NOLOCK)  
            ON RM.RequirementID = RR.RequirementID  
        LEFT JOIN PayRateTypeMaster PT WITH (NOLOCK)  
            ON PT.PayRateTypeID = RR.PayRateTypeID  
        LEFT JOIN JobTypeMaster JT WITH (NOLOCK)  
            ON RM.JobTypeID = JT.JobTypeID  
        LEFT JOIN CurrencyMaster CUR WITH (NOLOCK)  
            ON RM.CountryID = CUR.CountryID  
        LEFT JOIN AIDataLake.DBO.JobFitAnalysisMatchingParameters JFM WITH (NOLOCK)  
            ON JFM.RequirementID = RM.RequirementID  
        WHERE   
            RM.RequirementID = @RequirementID  
            AND RM.CompanyID = @CompanyID;  
  
        SET NOCOUNT OFF;  
    END TRY  
    BEGIN CATCH  
        EXEC uspErrorHandling;  
    END CATCH  
END;

GO

