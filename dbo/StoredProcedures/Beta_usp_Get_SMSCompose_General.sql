CREATE PROCEDURE [Beta_usp_Get_SMSCompose_General]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 11-15-2018
-- Description	: Get SMS Text Actionwise.
-- Parameters	: Exec [Beta_usp_Get_SMSCompose] 1,4445531,5,1081
-- =============================================
@CompanyID TINYINT
,@CandidateID INT=0
,@UserID INT=0	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;


	
		DECLARE @ActionDescription VARCHAR(500)
		
		SELECT 
			SiteUrl=''
			,cm.CandidateID			
			,SMSBody=@ActionDescription
			,cm.Home
			,cm.Work
			,cm.Mobile
			,UserID = @UserID
			,CompanyID = @CompanyID
		FROM Beta_vw_Candidate_All_Detail CM		
		WHERE Cm.CompanyID=@CompanyID
			AND cm.CandidateID=@CandidateID
     
	 SET NOCOUNT OFF;
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

