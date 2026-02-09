
CREATE PROCEDURE [Beta_usp_IU_CandidateSearchString]
-- =============================================
-- Author : Sweta Rana
-- Create date	: 11-5-2020
-- Description	: Insert/Update Candidate Search String
-- Parameters	: Exec [Beta_usp_IU_CandidateSearchString]
-- =============================================
		@CandidateSearchStringID int = 0        	
		,@SearchString VARCHAR(1000)=null	
		,@CandidateID	INT=0
		,@UserID INT=0
		,@CompanyID TINYINT=NULL

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
			IF NOT EXISTS (SELECT 1 FROM CandidateSearchString WITH (NOLOCK) WHERE CandidateSearchStringID= @CandidateSearchStringID)
 				BEGIN
					INSERT INTO  CandidateSearchString(SearchString,CandidateID,UserID,CreatedDate,CompanyID )
					VALUES(@SearchString,@CandidateID,@UserID,GETDATE(),@CompanyID )
				END
			ELSE
				BEGIN
					UPDATE  CandidateSearchString
									Set SearchString=@SearchString, CandidateID= @CandidateID, 
									UserID = @UserID
									,CompanyID=@CompanyID
								where @CandidateSearchStringID=@CandidateSearchStringID
					
				END	
			
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

