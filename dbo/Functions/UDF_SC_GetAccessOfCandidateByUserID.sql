CREATE FUNCTION [dbo].[UDF_SC_GetAccessOfCandidateByUserID]    
-- =============================================    
-- Author:  Vaibhavi Raval    
-- Create date: 30 July 2020    
-- Description: To know whether user has candidate contact details access    
-- =============================================    
(    
-- Add the parameters for the function here    
@UserID      INT = 0,    
@CandidateID INT = 0)    
RETURNS INT    
AS    
     BEGIN    
         -- Declare the return variable here    
         DECLARE @Res INT= 0, @RID INT= 0, @CompID INT= 0;    
    
         -- Add the T-SQL statements to compute the return value here    
         IF @UserID > 0    
             BEGIN    
                 SELECT @RID = RoleID,    
                        @CompID = CompanyID    
                 FROM UserMaster WITH (NOLOCK)    
                 WHERE UserID = @UserID;    
             END;    
         SELECT @Res = CASE    
                           WHEN(@RID NOT IN(4, 5)    
                       AND @CompID = 1    
                       AND (((EXISTS    
                             (    
                                 SELECT CandidateID    
                                 FROM vw_SC_CandidateCurrentStageIfSSIOH a    
                                 WHERE a.CandidateID = @CandidateID    
                             ))    
                             AND ((    
                                  (    
                                      SELECT IsApproved    
                                      FROM SendRequestForCandidate WITH (NOLOCK)    
                                      WHERE RequestSentBy = @UserID    
                                            AND CandidateID = @CandidateID    
                                            AND ActionTakenBy IS NOT NULL    
                                  ) = 1)    
                                  OR ((    
                                      (    
                                          SELECT TOP 1 UserID    
                                          FROM MultipleSelection MS WITH (NOLOCK)    
                                               JOIN SingleSelection SS WITH (NOLOCK) ON MS.SelectionID = SS.SelectionID    
                                               JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID    
                                                                                 AND S.CandidateID = @CandidateID    
                                          WHERE MS.ActionTaken IN(3, 4, 5, 6, 7)    
                                          ORDER BY MS.ActionTaken DESC    
                                      ) = @UserID)))))    
                OR (NOT EXISTS    
                   (    
                       SELECT CandidateID    
                       FROM vw_SC_CandidateCurrentStageIfSSIOH a    
                       WHERE a.CandidateID = @CandidateID    
                   ))    
                OR (NOT EXISTS    
                   (    
                       SELECT 1    
                       FROM Selection S WITH (NOLOCK)    
                       WHERE S.CandidateID = @CandidateID    
                   ))    
       OR ((    
                                      (    
                                          SELECT TOP 1 UserID    
                                          FROM MultipleSelection MS WITH (NOLOCK)    
                                               JOIN SingleSelection SS WITH (NOLOCK) ON MS.SelectionID = SS.SelectionID    
                                               JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID    
                                                                                 AND S.CandidateID = @CandidateID    
                                          WHERE MS.ActionTaken IN(3, 4, 5, 6, 7)    
                                          ORDER BY MS.ActionTaken DESC    
                                      ) = @UserID))    
       )    
         OR (@RID NOT IN(4, 5)    
         AND @CompID = 1    
         AND 1 = 1)    
         OR (@RID NOT IN(7)             AND @CompID <> 1    
         AND 1 = 1)    
         OR (@RID IN(7)    
                 AND 1 = 1)    
                           THEN 1    
         ELSE 0    
                       END;    
    
         -- Return the result of the function    
         RETURN @Res;    
     END;

GO

