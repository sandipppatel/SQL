CREATE PROCEDURE [usp_IU_CandidateAvailability]
-- =============================================
-- Author		: nikita
-- Create date	: 14-10-2015
-- Description	: Insert/update CandidateAvailability
-- Parameters	: Exec [usp_IU_CandidateAvailability] NULL,N'Within 1 weeks',NULL,98001
-- =============================================
-- Add the parameters for the stored procedure here		
	  @AvailablityDate DATETIME=null
	 ,@AvailableWithIn VARCHAR(100)=null
	 ,@Comment VARCHAR(200)=null
	 ,@CandidateID INT=0
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT=0
	
	IF(@CandidateID<>0)
	BEGIN
	IF( NOT EXISTS(SELECT 1 FROM [CandidateAvailability] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
		BEGIN
			IF((@AvailableWithIn is not null and @AvailableWithIn!='')
			or
			(@AvailablityDate is not null and @AvailablityDate!=''))		
				--insert
				BEGIN
					INSERT INTO [dbo].[CandidateAvailability]
									( 
										 AvailablityDate
										,AvailableWithIn
										,Comment
										,CandidateID
									)  
								VALUES 
									(            
									     @AvailablityDate
										,RTRIM(LTRIM(@AvailableWithIn))
										,RTRIM(LTRIM(@Comment))
										,@CandidateID
									) 
				END
		END
	--update
	ELSE
		BEGIN
			IF((@AvailableWithIn is not null and @AvailableWithIn!='')
			or
			(@AvailablityDate is not null and @AvailablityDate!=''))	
				BEGIN
					UPDATE  [dbo].[CandidateAvailability] 
							SET 
								 AvailablityDate=@AvailablityDate
								,AvailableWithIn=RTRIM(LTRIM(@AvailableWithIn))
								,Comment=RTRIM(LTRIM(@Comment))
						WHERE CandidateID = @CandidateID
				END
			ELSE
				BEGIN
					DELETE [dbo].[CandidateAvailability] 
						WHERE CandidateID = @CandidateID
				END
			
		END
	
	END
	
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

