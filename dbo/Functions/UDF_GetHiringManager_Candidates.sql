CREATE FUNCTION [dbo].[UDF_GetHiringManager_Candidates](
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	14 Dec 2020
-- Description:	To get hiring manager''s candidates
-- =============================================
-- Add the parameters for the function here
@UserID INT = 0)
RETURNS @CandidateID TABLE
(
-- Add the column definitions for the TABLE variable here
CID INT
)
AS
     BEGIN
         -- Fill the table variable with the rows for your result set        
         INSERT INTO @CandidateID
                SELECT DISTINCT
                       CM.CandidateID
                FROM Selection S1 WITH (NOLOCK)
                     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID
                     INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                     INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S1.CandidateID
                     INNER JOIN SubmissionTxn ST1 WITH (NOLOCK) ON ST1.MultipleSelectionID = MS.MultipleSelectionID
                     INNER JOIN SubmissionMaster SM1 WITH (NOLOCK) ON SM1.SubmissionID = ST1.SubmissionID
                     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S1.RequirementID
                     INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.RequirementID = RM.RequirementID
                     INNER JOIN ClientHiringManagerMaster CHMM WITH (NOLOCK) ON CHMM.ClientHiringManagerID = RHMT.ClientHiringManagerID
                     INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserEmail = CHMM.Email
                WHERE((SS.ActionID > 3
                       AND SS.ActionID <= 6)
                      OR (SS.ActionID = 3
                          AND SM1.SubmissionStatus = 2))
                     AND UM.UserID = @UserID;
         RETURN;
     END;

GO

