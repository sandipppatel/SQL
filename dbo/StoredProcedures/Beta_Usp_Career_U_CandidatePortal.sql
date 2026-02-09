CREATE PROCEDURE [Beta_Usp_Career_U_CandidatePortal]
-- =============================================  
-- Author:  Srishti Gaur  
-- Create date: 24-April-2024 
-- Description: update Candidate Portal 
--=============================================  

@CandidateID INT,
@PortalNameID INT

AS
BEGIN
	BEGIN TRY
		IF EXISTS(SELECT 1 FROM CandidatePortal WITH (NOLOCK) WHERE CandidateID = @CandidateID)
		BEGIN
			Update CandidatePortal set PortalNameID = @PortalNameID where CandidateID = @CandidateID
		END
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

