
CREATE PROCEDURE [Usp_SC_Comm_U_UpdateCancelMentorship] 
-- =============================================
-- Author:		Aravindhan
-- Create date: 19-Mar-2023
-- Description:	To update Cancel Mentorship
-- =============================================
-- Add the parameters for the stored procedure here
@CommunityRequestDetailID			    INT	= 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
	Declare @ID INT = 0;
	IF ( @CommunityRequestDetailID > 0)

		BEGIN

					UPDATE [dbo].[CommunityRequestDetail] 
					SET 					   
					   IsRequestCancel = 1
					WHERE [CommunityRequestDetailID] = @CommunityRequestDetailID
					SET @ID = 1

		END 
	  		

	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling;
        SELECT *
        FROM UDF_GetSPStatusAndMessage(0, 207);
	END CATCH
  SELECT @ID;
	SET NOCOUNT OFF; 
END

GO

