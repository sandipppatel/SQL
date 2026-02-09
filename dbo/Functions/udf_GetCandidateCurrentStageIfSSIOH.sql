CREATE FUNCTION [dbo].[udf_GetCandidateCurrentStageIfSSIOH]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	20 Apr 2020
-- Description:	Return 1 if candidate is on submission, shortlist, interview, offer or hired stage else 0
-- =============================================
(
-- Add the parameters for the function here
@CandidateID INT = 0
)
RETURNS INT
AS
     BEGIN
         -- Declare the return variable here
         DECLARE @RES INT= 0;
         SET @RES =
         (
             SELECT CASE
                        WHEN EXISTS
             (
                 SELECT TOP 1 1
                 FROM Selection S1 WITH (NOLOCK)
                      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID
                      INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                      LEFT JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                      LEFT JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                      LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                      LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                      LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
				  LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID				  -- project status (1,direct, convt to perm,)
                 WHERE((SS.ActionID = 7
                        AND (HSM.HiringStatusID IN(1, 2)) and EPSD.EmploymentProjectStatusMasterID IN (1,9,11))
                 OR (SS.ActionID IN(4, 5, 6))
                 OR (SS.ActionID = 3
                     AND SM.SubmissionStatus = 2))
                 AND S1.CandidateID = @CandidateID
             )
                        THEN 1
                        ELSE 0
                    END            
         );
         SET @RES = ISNULL(@RES, 0);
         -- Return the result of the function
         RETURN @RES;
     END;

GO

