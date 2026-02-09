
CREATE PROCEDURE [usp_IU_CandidateAdditionalInfo]
-- =============================================
-- Author		: nikita
-- Create date	: 14-10-2015
-- Description	: Insert CandidateAdditionalInfo 
-- Parameters	: Exec [usp_IU_CandidateAdditionalInfo] 
-- =============================================
-- Add the parameters for the stored procedure here		
	     --@AvailabilityID int=0
		 @AvailablityDate datetime=null
		,@AvailableWithIn varchar(100)=null
		,@Comment varchar(200)=null
		,@Relocation bit=0

		--,@CandidateTravelID int=0
		,@TravelID int=0		
		
		,@Cities VARCHAR(MAX) = NULL
		,@States VARCHAR(MAX) = NULL
		,@CandidateID int=0
		,@FromCareerBuilder bit=0

AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	declare @ID int=0
	
	--update CandidateMaster-Relocation
	if(@CandidateID!=0)
	begin
		Update [dbo].[CandidateMaster]
				SET Relocation=@Relocation
			where  CandidateID =@CandidateID 

	
		 --add/update CandidateAvailability
		 Exec @ID=dbo.usp_IU_CandidateAvailability 
								 --@AvailabilityID
								 @AvailablityDate
								 ,@AvailableWithIn
								 ,@Comment
								 ,@CandidateID
		


		--add/update CandidateTravel
		Exec @ID=[dbo].[usp_IU_CandidateTravel]
								 --@CandidateTravelID
								 @TravelID 
								,@CandidateID 

		 --add/update CandidateRelocation
		Exec @ID=[dbo].[usp_Candidate_Relocation]
								 @CandidateID 
								,@Cities 
								,@States
								,@FromCareerBuilder 

	end
	
	SELECT  @ID 
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

