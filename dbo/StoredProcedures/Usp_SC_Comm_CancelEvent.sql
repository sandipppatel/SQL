
CREATE PROCEDURE [Usp_SC_Comm_CancelEvent]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 30 JAN 2023
-- Description	: Cancel event
-- EXEC [Usp_SC_Comm_CancelEvent] 1
-- =============================================
@CommunityEventID	INT  = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		UPDATE CommunityEventMaster 
		SET [IsActive] = 0
		WHERE CommunityEventID = @CommunityEventID
		
		SELECT @CommunityEventID
	END TRY
	BEGIN CATCH
        EXEC dbo.Usperrorhandling;     
    END CATCH;
END

GO

