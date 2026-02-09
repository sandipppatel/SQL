
CREATE PROCEDURE [Usp_SC_U_CandidateAttribute_ByIPAddress]
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 2024-08-28    
-- Description: Update candidate attribute    
-- =============================================    

@AttributeName AS NVARCHAR(200),
@CandidateID AS INT,
@IpAddress AS VARCHAR(15),
@BrowserInfo AS NVARCHAR(MAX),
@UserId AS INT = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		
		DECLARE @CandidateAttributeID AS INT = NULL;

		SET @CandidateAttributeID = (SELECT
			TOP 1
				CandidateAttributeID
			FROM CandidateAttribute CA WITH (NOLOCK)
			WHERE CA.AttributeName = @AttributeName
			AND CA.CandidateID = 0
			AND CA.IpAddress = @IpAddress
			AND CA.BrowserInfo = @BrowserInfo
			ORDER BY CA.CandidateAttributeID DESC);

		IF(@CandidateAttributeID IS NOT NULL)
		BEGIN
			UPDATE [dbo].[CandidateAttribute]
				SET CandidateID = @CandidateID
				   ,[UpdatedDate] = GETDATE()
				   ,[UpdatedBy] = @UserId
				WHERE CandidateAttributeID = @CandidateAttributeID;


				DELETE FROM CandidateAttribute
				WHERE AttributeName = @AttributeName
					AND CandidateID = 0
					AND IpAddress = @IpAddress
					AND BrowserInfo = @BrowserInfo
					AND CandidateAttributeID != @CandidateAttributeID; 
		END;
		 
		SELECT
			1;

		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

