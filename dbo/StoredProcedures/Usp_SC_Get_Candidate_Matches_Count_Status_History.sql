  
  
  
CREATE PROCEDURE [Usp_SC_Get_Candidate_Matches_Count_Status_History]  
-- ===============================================================================================  
-- Author  : Haresh Kyada  
-- Create date : 14 Jul 2022  
-- Description : Get the job status history count for the candidate based on employer or client  
-- Parameters : Exec [Usp_SC_Get_Candidate_Matches_Count_Status_History] 3462,958750  
  
  
-- Revised History:  
 --  Name : Sunil Patel  
 -- Date : 30th Sept 2022  
 -- DESC : Fix issue of not selected tab in offer management showing incorrect count  
 /*
 1.	11-03-2025	Suchit	Company id added
 */
  
-- ===============================================================================================  
@ClientID INT=0,  
@CandidateID INT=0,
@CompanyID INT = 0
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
  
    --DECLARE @SPClientID INT=0  
    --SELECT @SPClientID=ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID  
    --SET @ClientID=@SPClientID  
  
            ;WITH TMP  
                  AS (SELECT ISNULL(S.CandidateID, 0) AS CandidateID,  
                             COUNT(CASE ss.ActionID  
                                       WHEN 1  
                                       THEN ss.ActionID  
                                   END) AS 'Assessment',  
                             COUNT(CASE ss.ActionID  
                                       WHEN 2  
                                       THEN ss.ActionID  
                                   END) AS 'Prospective',  
                             COUNT(CASE  
                                       WHEN ss.ActionID = 3  
                                            AND SM.SubmissionStatus = 2  
                                       THEN ss.ActionID  
                                   END) AS 'Submission',  
                             COUNT(CASE  
                                       WHEN ss.ActionID = 3  
                                            AND SM.SubmissionStatus = 1  
                                       THEN ss.ActionID  
                                   END) AS 'ReadyToSubmit',  
                             COUNT(CASE ss.ActionID  
                                       WHEN 4  
                                       THEN ss.ActionID  
                                   END) AS 'Shortlisted',  
                             COUNT(CASE ss.ActionID  
                                       WHEN 5  
                                       THEN ss.ActionID  
                                   END) AS 'Interview',  
                             COUNT(CASE ss.ActionID  
                                       WHEN 6  
                                       THEN ss.ActionID  
                                   END) AS 'OfferReceived',  
                             COUNT(CASE ss.ActionID  
                                       WHEN 7  
                                       THEN ss.ActionID  
                                   END) AS 'OfferAccepted',  
                             COUNT(CASE ss.ActionID  
                                       WHEN 8  
                                       THEN ss.ActionID  
                                   END) AS 'NotSubmitted',  
                             COUNT(CASE ss.ActionID  
                                       WHEN 9  
                                       THEN ss.ActionID  
                                   END) AS 'Rejected',  
                             COUNT(CASE ss.ActionID  
                                       WHEN 10  
                                       THEN ss.ActionID  
                                   END) AS 'Withdraw'  
          
          
       ,OnBoarding=(SELECT COUNT(S.SelectionID)       
        FROM Selection S WITH(NOLOCK)  
        INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID  
        INNER JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID  
        INNER JOIN ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID  
        INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID  
        INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
        INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
        WHERE SS.ActionID = 7  
         AND MS.ActionTaken = 7  
         AND  OAM.HiringStatusID IN (1)   
         AND RM.ClientID=@ClientID  
		 AND RM.CompanyID = @CompanyID
         AND S.CandidateID=S.CandidateID  
         AND S.CandidateID =@CandidateID)  
                      FROM SingleSelection SS WITH (NOLOCK)  
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = SS.SelectionID  
                                 AND ss.ActionID = Ms.ActionTaken  
                           INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = sS.SelectionID  
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID  
                           INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = Rm.ClientID  
                           LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.MultipleSelectionID = MS.MultipleSelectionID  
                           LEFT JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = sTxn.SubmissionID  
         WHERE S.CandidateID=@CandidateID AND   
         RM.ClientID=@ClientID AND  RM.CompanyID = @CompanyID 
                       GROUP BY S.CandidateID  
                                 )     
           
                  SELECT CM.CandidateID,                         
                         ISNULL(tt.Assessment, 0) AS AppliedJob,  
                         ISNULL(tt.Prospective, 0) AS Prospective,  
                         ISNULL(tt.Submission, 0) AS Submission,  
                         ISNULL(tt.ReadyToSubmit, 0) AS ReadyToSubmit,                    
                         ISNULL(tt.Shortlisted, 0) AS Shortlisted,  
                         ISNULL(tt.Interview, 0) AS Interview,  
                         ISNULL(tt.OfferReceived, 0) AS ExtendOffer,  
                         ISNULL(tt.OfferAccepted, 0) AS OfferAccepted,  
                         ISNULL(tt.NotSubmitted, 0) AS NotSelected,  
                         ISNULL(tt.Rejected, 0) AS Rejected,  
                         ISNULL(tt.Withdraw, 0) AS Withdraw,  
       PotentialMatches = ISNULL((SELECT COUNT(RSM.CandidateID) FROM ResumeMatch RSM WITH (NOLOCK)  
        INNER JOIN RequirementMaster RM WITH(NOLOCK)  
         ON RM.RequirementID=RSM.RequirementID  
        WHERE RM.ClientID=@ClientID   AND RM.CompanyID = @CompanyID
         AND RSM.CandidateID =@CandidateID  
         AND RM.RequirementID NOT IN(Select RequirementID FROM Selection WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
        ),0)  
       ,ISNULL(tt.OnBoarding, 0) AS OnBoarding  
  
       --,ISNULL(tt.Prospective, 0)+  
       --ISNULL(tt.Submission, 0) +  
       --ISNULL(tt.Shortlisted, 0)+  
       --ISNULL(tt.Interview, 0) +  
       --ISNULL(tt.OfferReceived, 0)+  
       --ISNULL(tt.OfferAccepted, 0)+  
       --ISNULL(tt.Rejected, 0) +  
       --ISNULL(tt.PotentialMatches, 0) +  
       --ISNULL(tt.OnBoarding, 0) AS AppliedJob  
                  FROM CandidateMaster CM WITH (NOLOCK)   
                       LEFT JOIN tmp tt  
      ON CM.CandidateID = tt.CandidateID  
        WHERE CM.CandidateID=@CandidateID  
                         
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

