


CREATE PROCEDURE [Beta_usp_IU_Candidate_Travel]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 22/11/2017
	-- Description	: Insert/update CandidateTravel
	-- Parameters	: Exec [usp_IU_Candidate_Travel] 7,25379
-- =============================================
-- Add the parameters for the stored procedure here		
@TravelID INT=0
,@CandidateID  INT=0
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;
	IF(@CandidateID!=0)
		BEGIN
			IF(@TravelID<>0)	
				BEGIN
					IF(NOT EXISTS(SELECT 1 FROM [CandidateTravel] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
						BEGIN
							INSERT INTO [dbo].[CandidateTravel](TravelID,CandidateID,CompanyID)  
								VALUES (@TravelID,@CandidateID,@CompanyID) 
						END
					ELSE
						BEGIN
							UPDATE  [dbo].[CandidateTravel] 
							SET TravelID=@TravelID   
								,CompanyID=@CompanyID
							WHERE CandidateID = @CandidateID
						END
				END
			ELSE
				BEGIN
					DELETE FROM [dbo].[CandidateTravel] 
						WHERE CandidateID = @CandidateID
				END
		END
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

