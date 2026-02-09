CREATE PROCEDURE [usp_IU_CandidateVisa]
-- =============================================
-- Author		: Nikita
-- Create date	: 06-10-2015
-- Description	: Insert/update CandidateVisa
-- Parameters	: Exec [usp_IU_CandidateVisa] 13,NULL,514514
-- =============================================
-- Add the parameters for the stored procedure here		
      -- @CandidateVisaID INT=0
	  @VisaID INT=0
	  ,@VisaExpiryDate DATETIME=NULL
	  ,@CandidateID  INT=0
	  ,@VisaNote	varchar(500)= NULL
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	
	IF(@CandidateID!=0)
	BEGIN
	IF(NOT EXISTS(SELECT 1 FROM [CandidateVisa] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
		BEGIN
			IF(@VisaID!=0)		
				--insert
				BEGIN
					INSERT INTO [dbo].[CandidateVisa]
									( 
										 VisaID
										,VisaExpiryDate
										,CandidateID
										,VisaNote
									)  
								VALUES 
									(            
									     @VisaID
										,@VisaExpiryDate
										,@CandidateID
										,@VisaNote
									) 
				END
		END
	--update
	--ELSE
	--	BEGIN
	--		IF(@VisaID!=0)	
	--			BEGIN
	--				UPDATE  [dbo].[CandidateVisa] 
	--						SET 
	--							VisaID=@VisaID
	--							,VisaExpiryDate=@VisaExpiryDate
	--							,VisaNote = @VisaNote
	--					WHERE CandidateID=@CandidateID
	--			END
	--		ELSE
	--			BEGIN
	--				DELETE [dbo].[CandidateVisa] 
	--					WHERE CandidateID=@CandidateID
	--			END
			
	--	END
	
	END
	
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

