

CREATE PROCEDURE [usp_IU_ProfileCreationFromEmailRcvSvr]
-- =============================================
-- Author:		nikita
-- Create date: 03-12-2015
-- Description: Insert/update ProfileCreationFromEmailRcvSvr
/*
Parameters	:	

Declare @Id int =0
Exec [usp_IU_ProfileCreationFromEmailRcvSvr]  2,660427,	1,@Id output

*/
-- =============================================
-- Add the parameters for the stored procedure here		
	   @ProfileCreationID int =0
	  ,@EmailReceiveFromSvcID int =0
	  ,@IsProfileCreated  bit=0
	  ,@CandidateID int =0
	  ,@ID int output
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	
	
	if(@ProfileCreationID=0)
	--insert
	begin
	 INSERT INTO [dbo].[ProfileCreationFromEmailRcvSvr]
          ( 
              EmailReceiveFromSvcID
			 ,IsProfileCreated
		 )  
     VALUES 
          (            
		     @EmailReceiveFromSvcID
		    ,@IsProfileCreated
          ) 
	SET  @ID=IDENT_CURRENT('ProfileCreationFromEmailRcvSvr')
	END
	--UPDATe
	ELSE
	BEGIN
	 UPDATE  [dbo].[ProfileCreationFromEmailRcvSvr] 
		SET  IsProfileCreated= @IsProfileCreated           
	 WHERE ProfileCreationID=@ProfileCreationID

	 IF (@IsProfileCreated=1    	
				AND @EmailReceiveFromSvcID <> 0
				AND @EmailReceiveFromSvcID IS NOT NULL
				AND @CandidateID <> 0
				AND @CandidateID IS NOT NULL
				)
		BEGIN
			IF (NOT EXISTS (SELECT 1
						FROM EmailReceiveFromSvcCandidate WITH (NOLOCK)
						WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcID
						)
					)
			BEGIN
				INSERT INTO [dbo].EmailReceiveFromSvcCandidate (
					EmailReceiveFromSvcID
					,CandidateID
					)
				VALUES (
					@EmailReceiveFromSvcID
					,@CandidateID
					)				
			END
			ELSE
				BEGIN
					update 	[dbo].EmailReceiveFromSvcCandidate
						set CandidateID=@CandidateID
					where 	EmailReceiveFromSvcID=@EmailReceiveFromSvcID
				END
			
		END

	 SET  @ID=@ProfileCreationID
	END

	
	
	SELECT  @ID 
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			SELECT 0;
		END CATCH;
END

GO

