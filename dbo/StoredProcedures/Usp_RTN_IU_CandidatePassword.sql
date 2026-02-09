

CREATE PROCEDURE [Usp_RTN_IU_CandidatePassword]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 04-12-2017
-- Description	: update Candidate master password
-- Parameters	:EXEC USP_RTN_IU_CandidatePassword 1,N'VS3IP8UHpKJxz0Yw4fVfAw=='		
-- Revised - Toseef Khilji - 14/03/2023 - Added input parameter @PasswordhashEncoded,@Salt and related code --toseef
-- =============================================	
@CandidateID int =0,
@NewPwd nvarchar(100)=NULL,
@PasswordHashEncoded NVARCHAR(2048)=NULL,
@Salt NVARCHAR(2048)=NULL

AS
BEGIN
	BEGIN TRY
	
	SET NOCOUNT ON;
	DECLARE @ID int=0

	IF (@PasswordHashEncoded IS NULL OR @PasswordHashEncoded = '')
	   BEGIN
				SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 108) --SELECT 108 AS MessageID 
				RETURN;		  
	END 	  

	if(@CandidateID<>0 
		and @CandidateID is not null)
		BEGIN   
	
		 -- SET @NewPwd = DBO.udf_EncryDecry(@NewPwd,1)
		  SET @NewPwd = @NewPwd

		  IF EXISTS (SELECT 1 FROM [dbo].[CandidateMaster] WHERE CandidateID = @CandidateID)
			 BEGIN
					 UPDATE [dbo].[CandidateMaster] SET [Password] = @NewPwd, [PasswordHashEncoded] = @PasswordHashEncoded,
			                    Salt=CONVERT(varbinary(32), CONVERT(nvarchar(max),@Salt)) 
			        WHERE CandidateID = @CandidateID

				SELECT * FROM dbo.UDF_GetSPStatusAndMessage(1, 18) -- SELECT 18 AS MessageID 
				RETURN 
			 END
		  ELSE 
			 BEGIN
				SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 202) -- SELECT 202 AS MessageID
				RETURN
			 END	 
		END
	ELSE
	   BEGIN
			 SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 203) -- SELECT 203 AS MessageID
			 RETURN;	   
	   END
	
	END TRY       
		  BEGIN CATCH
			 SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 203) -- SELECT 203 AS MessageID
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

