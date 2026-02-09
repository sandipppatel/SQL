CREATE PROCEDURE [usp_IU_CandidateTravel]
-- =============================================
-- Author		: Nikita
-- Create date	: 06-10-2015
-- Description	: Insert/update CandidateTravel
-- Parameters	: Exec [usp_IU_CandidateTravel] 7,25379
-- =============================================
-- Add the parameters for the stored procedure here		
       --@CandidateTravelID INT=0
	   @TravelID INT=0
	  ,@CandidateID  INT=0
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;
	
	
	IF(@CandidateID!=0)
	BEGIN
	IF(NOT EXISTS(SELECT 1 FROM [CandidateTravel] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
		BEGIN
			IF(@TravelID<>0)		
				--insert
				BEGIN
					INSERT INTO [dbo].[CandidateTravel]
									( 
										 TravelID
										,CandidateID
									)  
								VALUES 
									(            
									  	 @TravelID
										,@CandidateID
									) 
				END
		END
	--update
	ELSE
		BEGIN
			IF(@TravelID<>0)	
				BEGIN
					UPDATE  [dbo].[CandidateTravel] 
							SET TravelID=@TravelID   
						WHERE CandidateID = @CandidateID
				END
			ELSE
				BEGIN
					DELETE FROM [dbo].[CandidateTravel] 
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

