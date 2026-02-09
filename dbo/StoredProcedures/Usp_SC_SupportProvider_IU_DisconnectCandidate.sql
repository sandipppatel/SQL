
CREATE PROCEDURE[Usp_SC_SupportProvider_IU_DisconnectCandidate] 
-- ============================================= 
-- Author		: Shilpa Kulkarni 
-- Create date	: 12-08-2024
-- Description	: Insert or Update Candidate Company Mapping 
-- ============================================= 
@SupportProvideID int = 0, 
@CandidateID int = 0, 
@IsActive bit = 0 
,@StatusID INT =2 -- connection aprved 
AS 
BEGIN 
	BEGIN TRY 
	SET NOCOUNT ON; 
		BEGIN		 
			UPDATE [dbo].SupportProviderCandidateConnection 
			SET 
				[IsActive] = @IsActive	 
				,StatusID=@StatusID 
				,[ModifiedDate] = GETDATE() 
			WHERE SupportProviderID = @SupportProvideID 
				AND CandidateID=@CandidateID 
			select @CandidateID;		 
	END	      
END TRY        
		BEGIN CATCH 
			EXEC dbo.uspErrorHandling  
END CATCH; 
END

GO

