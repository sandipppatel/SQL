
CREATE PROCEDURE[Usp_SC_IU_EventAttachment]

-- =============================================
-- Author		: Haresh Kyada
-- Created On	: 04 JAN 2023
-- Description	: Save event attachment			
-- =============================================	
-- Add the parameters for the stored procedure here
@EventAttachmentID INT = 0,
@CommunityEventID INT = 0,
@CommunityMemberID INT = 0,
@FileName VARCHAR(300) = NULL,
@FileExtension VARCHAR(10) = NULL,
@FileType VARCHAR(255) = NULL,
@FileContent VARBINARY(MAX) = NULL
AS
BEGIN
	BEGIN TRY		
		INSERT INTO [dbo].[CommunityEventAttachment]
			([EventID]
			,[CommunityMemberID]
			,[FileName]
			,[FileExtension]
			,[FileType]
			,[FileContent]
			,[CompanyID]
			,[CreatedDate]
			)
		VALUES(@CommunityEventID
		   ,@CommunityMemberID
		   ,@FileName
		   ,@FileExtension
		   ,@FileType
		   ,@FileContent
		   ,1
		   ,GETDATE()) 
		SET @EventAttachmentID = IDENT_CURRENT('CommunityEventAttachment')
		
		SELECT @EventAttachmentID
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
		SELECT 0
	END CATCH;	 
END

GO

