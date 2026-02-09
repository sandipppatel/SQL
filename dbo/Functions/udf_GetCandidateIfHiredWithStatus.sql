CREATE FUNCTION [dbo].[udf_GetCandidateIfHiredWithStatus]
-- =============================================
-- Author:		Nevish Jariwala
-- Create date:	17-Apr-2020
-- Description:	To Get Candidate Hired Status
-- Exec udf_GetCandidateIfHiredWithStatus @CandidateID = 1
-- Revised by Nevish on 16th May 2023, for mutiple records comes, so we lost actual record, I added top 1 for solving this.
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
	    DECLARE @Status INT = 0;
	     SELECT TOP 1 @Status = ISNULL(EPSD.EmploymentProjectStatusMasterID, 0)
            FROM Selection S1 WITH (NOLOCK)
                INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID
                INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                                                                AND (SS.ActionID = 7)
                LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
			 LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
			 LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID				  
            WHERE HSM.HiringStatusID = 2
                AND S1.CandidateID = @CandidateID
			 AND SS.ActionID = 7
            AND MS.ActionTaken = 7
            AND OAM.HiringStatusID = 2

         SET @IsHired =
         (
             SELECT CASE
                        WHEN @Status IN (1,9,11)
                        THEN @Status
                        ELSE 0
                    END
         )

         -- Return the result of the function
         RETURN @IsHired;
     END;

GO

