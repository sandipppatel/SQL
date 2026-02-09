CREATE PROCEDURE [Beta_usp_Get_Redeployment_Candidate_Documents]
-- =============================================
-- Author: Shailesh Desai
-- Create date	: 30/Jan/2023
-- Description	: get Redeployment Document for individual 
-- Parameters	: Exec [Beta_usp_Get_Redeployment_Candidate_Documents] @@ID=1,@CompanyID=1
-- =============================================
@ID INT = 0	
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		SELECT ID
				,OfferAcceptedID
				,FileDocument
				,FileType
				,FileExtension
				,FileName
				,Notes
				,CandidateID
				,CreatedOrModifiedBy
				,CreatedDate
				,CompanyID
				,ModifiedBy
				,ModifiedDate
		 FROM RedeploymentConsultantNote WITH(NOLOCK)
		WHERE ID = @ID
			AND CompanyID=@CompanyID			
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

