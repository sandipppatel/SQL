
CREATE PROCEDURE [Usp_SC_Comm_I_MentorshipRequest] 
-- =============================================
-- Author:		Vishakha Thorave
-- Create date: 13-Mar-2023
-- Description:	To insert Mentorship Request
-- =============================================
-- Add the parameters for the stored procedure here
@UserID		INT	= 0,
@MentorID	INT	= 0,
@Description varchar(max) = null,
@CommunityRequestTypeID INT	= 0,
@CommunityGroupID INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	Declare @ID Int = 0;
	BEGIN TRY
			INSERT INTO [dbo].[CommunityRequest]
			  (
			   CommunityRequestTypeID,
			   RequestedBy,
			   RequestedDate,
			   Description,
			   CommunityGroupID)
		    VALUES
               (
			   @CommunityRequestTypeID,
			   @UserID,
			   GETDATE(),
			   @Description,
			   @CommunityGroupID)
		   
		    SET @ID = IDENT_CURRENT('CommunityRequest')

			INSERT INTO [dbo].[CommunityRequestDetail]
			  (
			   CommunityRequestID,
			   MentorId)
		    VALUES
               (
			   @ID,
			   @MentorID
			   )
		select @ID;
	END TRY
	BEGIN CATCH
	    select 0;
		EXEC dbo.Usperrorhandling;
	END CATCH
	SET NOCOUNT OFF; 
END

GO

