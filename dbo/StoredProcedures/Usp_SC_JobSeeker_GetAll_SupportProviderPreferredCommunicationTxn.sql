
CREATE PROCEDURE[Usp_SC_JobSeeker_GetAll_SupportProviderPreferredCommunicationTxn]
-- =============================================
-- Author:		Hresh
-- Create date: 1 Aug 2023
-- Description: Get all the User prefred communication for Support Provider setting page
-- Command : Usp_SC_JobSeeker_GetAll_SupportProviderPreferredCommunicationTxn 12245,32
-- =============================================
@UserID INT,
@CopmanyId INT
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			 PCM.PreferredCommunicationID
			,PCM.PreferredCommunicationText
			,PCM.PreferredCommunicationDesc
			,UPT.UserID
			,UPT.IsEmail
			,UPT.IsSMS
			,UPT.IsBrowser
		FROM PreferredCommunicationMaster PCM WITH(NOLOCK)
		LEFT JOIN UserPreferredCommunicationTxn UPT WITH(NOLOCK)
			ON UPT.PreferredCommunicationID=PCM.PreferredCommunicationID 
	    AND UPT.UserID = @UserID and UPT.CompanyID = @CopmanyId
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

