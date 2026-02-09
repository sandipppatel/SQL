
CREATE PROCEDURE [dbo].[usp_IU_EmailNotificationToCandidate]
-- =============================================
-- Author		: Nikita
-- Create date	: 24-09-2015
-- Description	: Insert EmailNotificationToCandidate 
-- Parameters	: Exec [usp_IU_EmailNotificationToCandidate] 1, 124512
-- =============================================
-- Add the parameters for the stored procedure here		
	   @IsEmailSent BIT
      ,@EmailToCandidateID INT
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID int=0
	if(@EmailToCandidateID!=0 and @EmailToCandidateID is not null)
	begin
	 INSERT INTO [dbo].[EmailNotificationToCandidate]
          ( 			
			 [EmailToCandidateID]
			,[IsEmailSent]
			,[ActualSendDatetime]
          )  
     VALUES 
          (            
			 @EmailToCandidateID 
			,@IsEmailSent 
			,GETDATE()
          ) 
	SET @ID = IDENT_CURRENT('EmailNotificationToCandidate')
	end
     select @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

