


CREATE PROCEDURE [Beta_usp_IU_Candidate_Availability]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 14-10-2015
	-- Description	: Insert/update CandidateAvailability
	-- Parameters	: Exec [usp_IU_Candidate_Availability] NULL,N'Within 1 weeks',NULL,98001
-- =============================================
-- Add the parameters for the stored procedure here		
@AvailablityDate DATETIME=null
,@AvailableWithIn VARCHAR(100)=null
,@Comment VARCHAR(200)=null
,@CandidateID INT=0
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT=0
	
	IF(@CandidateID<>0)
		BEGIN
			IF((@AvailableWithIn IS NOT NULL AND @AvailableWithIn!='')
					OR (@AvailablityDate IS NOT NULL AND @AvailablityDate!=''))		
					--insert
				BEGIN
					IF( NOT EXISTS(SELECT 1 FROM [CandidateAvailability] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
						BEGIN
							INSERT INTO [dbo].[CandidateAvailability]
							( 
								AvailablityDate
								,AvailableWithIn
								,Comment
								,CandidateID
								,CompanyID
							)  
							VALUES 
							(            
								@AvailablityDate
								,RTRIM(LTRIM(@AvailableWithIn))
								,RTRIM(LTRIM(@Comment))
								,@CandidateID
								,@CompanyID
							) 
						END
					ELSE
						BEGIN
							UPDATE  [dbo].[CandidateAvailability] 
							SET AvailablityDate=@AvailablityDate
								,AvailableWithIn=RTRIM(LTRIM(@AvailableWithIn))
								,Comment=RTRIM(LTRIM(@Comment))
								,CompanyID=@CompanyID
							WHERE CandidateID = @CandidateID
						END
				END
			ELSE
				BEGIN
					DELETE [dbo].[CandidateAvailability] 
						WHERE CandidateID = @CandidateID
				END			
		END
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

