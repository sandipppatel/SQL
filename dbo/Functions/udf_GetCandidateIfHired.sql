CREATE FUNCTION [dbo].[udf_GetCandidateIfHired]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	3 march 2020
-- Description:	To get candidatename for masking
--  SELECT dbo.udf_GetCandidateNameForMasking(5, 0, 1224)
-- =============================================
(
-- Add the parameters for the function here
@CandidateID INT = 0
)
RETURNS INT
AS
     BEGIN
         -- Declare the return variable here
         DECLARE @IsHired INT= 0;
         SET @IsHired =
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
             )
                        THEN 1
                        ELSE 0
                    END
             FROM CandidateMaster CM WITH (NOLOCK)
             WHERE CandidateID = @CandidateID
         );
             
             

         -- Return the result of the function
         RETURN @IsHired;
     END;

GO

