
CREATE PROCEDURE [Beta_usp_IU_RCCaseStatusDetails]
	-- =============================================
	-- Author		:SHAILESH DESAI
	-- Create date	: 14/FEB/2019
	-- Description	: insert RCCaseStatus Update
	-- Parameters	: Exec [Beta_usp_IU_RCCaseStatusDetails]	
	-- =============================================
	
	@CaseMasterID INT = 0    
    ,@CaseStatusID INT = 0
    ,@Comment VARCHAR(500) = ''
    ,@CreatedOrModifiedBy INT = 0
    ,@CompanyID TINYINT=0
	
AS
BEGIN
	BEGIN TRY

	DECLARE @ID INT = 0

		IF(@CaseMasterID <> 0)
				BEGIN
					INSERT INTO [dbo].RCCaseDetail(
								CaseMasterID
								,CaseStatusID
								,Comments
								,CreatedBy
								,CreatedDate
								,CompanyID										
								)
							VALUES(
								@CaseMasterID
								,@CaseStatusID
								,@Comment
								,@CreatedOrModifiedBy
								,GETDATE()
								,@CompanyID
								)
								
					UPDATE [dbo].RCCaseMaster
						SET CurrentCaseStatusID = @CaseStatusID
						WHERE CaseMasterID = @CaseMasterID
						SET @ID = @CaseMasterID  								
				END 
		

		SELECT @ID
		      
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

