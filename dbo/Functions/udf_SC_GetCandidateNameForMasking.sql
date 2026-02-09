CREATE FUNCTION [dbo].[udf_SC_GetCandidateNameForMasking]  
-- =============================================  
-- Author:  Vaibhavi Raval  
-- Create date: 3 march 2020  
-- Description: To get candidatename for masking  
--  SELECT dbo.udf_GetCandidateNameForMasking(5, 0, 1224)  
-- =============================================  
(  
-- Add the parameters for the function here  
@CandidateID   INT = 0,  
@UserID        INT = 0,  
@RequirementID INT = 0  
)  
RETURNS VARCHAR(100)  
AS  
     BEGIN  
         -- Declare the return variable here  
         DECLARE @CandidateName VARCHAR(100)= NULL;  
         IF @UserID <> 0  
             BEGIN  
                 SET @CandidateName =  
                 (  
                     SELECT CASE  
                                WHEN EXISTS  
                     (  
                         SELECT 1  
                         FROM Selection S1 WITH (NOLOCK)  
                              INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID  
                              INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
                                                                             AND (SS.ActionID = 7)  
                              LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
                              LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID  
                              LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID  
                         WHERE HSM.HiringStatusID = 2  
                               AND S1.CandidateID = @CandidateID  
                               AND (EXISTS  
                                   (  
                                       SELECT TOP 1 1  
                                       FROM RequirementMaster RM WITH (NOLOCK)  
                                            INNER JOIN ClientUserTxn CUT ON RM.ClientID = CUT.ClientID  
            INNER JOIN UserMaster U ON U.UserID = CUT.UserID  
                                       WHERE RM.RequirementID = s1.RequirementID  
                                             AND CUT.UserID = @UserID AND U.RoleID = 7  
                                   ))  
                     )  
                                THEN ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), cm.Email)  
                                WHEN EXISTS  
                     (  
                         SELECT TOP 1 1  
                         FROM Selection S1 WITH (NOLOCK)  
                              INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID  
                              INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
                                                                             AND (SS.ActionID <= 7)  
                                                                             AND (SS.ActionID >= 5)  
                                                                             AND S1.CandidateID = @CandidateID  
                              LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
                              LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID  
                              LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID  
                                                                                AND HSM.HiringStatusID = 1  
                         WHERE(EXISTS  
                              (  
                                  SELECT TOP 1 1  
                                  FROM RequirementMaster RM WITH (NOLOCK)  
                                       INNER JOIN ClientUserTxn CUT ON RM.ClientID = CUT.ClientID  
                                  INNER JOIN UserMaster U ON U.UserID = CUT.UserID  
                                       WHERE RM.RequirementID = s1.RequirementID  
                                             AND CUT.UserID = @UserID AND U.RoleID = 7  
                              ))  
                     )  
                                THEN FirstName + ' (' + CM.CandidateCode + ')'  
                                ELSE ISNULL(CM.CandidateCode, '--')  
                            END  
                     FROM CandidateMaster CM WITH (NOLOCK)  
                     WHERE CandidateID = @CandidateID  
                 );  
             END;  
         ELSE  
         IF @RequirementID <> 0  
             BEGIN  
                 SET @CandidateName =  
                 (  
                     SELECT CASE  
                                WHEN EXISTS  
                     (  
                         SELECT 1  
                         FROM Selection S1 WITH (NOLOCK)  
                              INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID  
                              INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
                                                                             AND (SS.ActionID = 7)  
                              LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
                              LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID  
                              LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID  
                         WHERE HSM.HiringStatusID = 2  
                               AND S1.CandidateID = @CandidateID  
                               AND (EXISTS  
                                   (  
                                       SELECT TOP 1 1  
                                       FROM RequirementMaster RM WITH (NOLOCK)  
                                            INNER JOIN ClientUserTxn CUT ON RM.ClientID = CUT.ClientID  
                                       WHERE RM.RequirementID = s1.RequirementID  
                                             AND RM.RequirementID = @RequirementID  
                                   ))  
                     )  
                                THEN ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), cm.Email)  
                                WHEN EXISTS  
                     (  
                         SELECT TOP 1 1  
                         FROM Selection S1 WITH (NOLOCK)  
                              INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID  
                              INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
                                                                             AND (SS.ActionID <= 7)  
                                                                             AND (SS.ActionID >= 5)  
                                                                             AND S1.CandidateID = @CandidateID  
                              LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
                              LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID  
                              LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID  
                                                                                AND HSM.HiringStatusID = 1  
                         WHERE(EXISTS  
                              (  
                                  SELECT TOP 1 1  
                                  FROM RequirementMaster RM WITH (NOLOCK)  
                                       INNER JOIN ClientUserTxn CUT ON RM.ClientID = CUT.ClientID  
                                  WHERE RM.RequirementID = s1.RequirementID  
                                        AND RM.RequirementID = @RequirementID  
                              ))  
                     )  
                                 THEN FirstName + ' (' + CM.CandidateCode + ')'  
                                ELSE ISNULL(CM.CandidateCode, '--')  
                            END  
                     FROM CandidateMaster CM WITH (NOLOCK)  
                     WHERE CandidateID = @CandidateID  
                 );  
             END;  
  
         -- Return the result of the function  
         RETURN @CandidateName;  
     END;

GO

