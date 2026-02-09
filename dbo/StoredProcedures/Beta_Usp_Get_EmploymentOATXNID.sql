
CREATE PROCEDURE [Beta_Usp_Get_EmploymentOATXNID]

-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	6th Nov 2019
-- Description:	Get EmploymentOATXNID by candidateid and requirementid
-- =============================================
-- Add the parameters for the stored procedure here
@CandidateID       INT = 0,
@RequirementID     INT = 0,
@EmploymentOATXNID INT OUTPUT
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY
             -- Insert statements for procedure here
             SELECT @EmploymentOATXNID =
             (
                 SELECT EOAT.EmploymentOATXNID
                 FROM EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK)
                      JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
                      JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                      JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                 WHERE S.RequirementID = @RequirementID
                       AND S.CandidateID = @CandidateID
             );
             RETURN @EmploymentOATXNID;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

