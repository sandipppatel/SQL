CREATE PROCEDURE [usp_IU_CandidatePassword]
-- =============================================
-- Author		: Nikita
-- Create date	: 29-03-2016
-- Description	: update Candidate master password
-- Parameters	:EXEC usp_IU_CandidatePassword 1,N'VS3IP8UHpKJxz0Yw4fVfAw=='		
-- =============================================	
       @CandidateID int =0	 
	  --,@Password nvarchar(100)=null
	  ,@PasswordHashEncoded Nvarchar(2048) = null
      ,@Salt varbinary(32) = null
AS
BEGIN
	BEGIN TRY
	
	SET NOCOUNT ON;
	declare @ID int=0
	
	if(@CandidateID<>0 
		and @CandidateID is not null) 
		--and @Password is not null)
		
		begin   
			Update  [dbo].[CandidateMaster] 
					 SET --Password=@Password,
					     PasswordHashEncoded = @PasswordHashEncoded,
						 Salt = @Salt
			where  CandidateID =@CandidateID
			Set  @ID= @CandidateID 	
		end
	
	SELECT  @ID 
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

