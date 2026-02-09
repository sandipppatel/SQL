
CREATE PROCEDURE [Beta_usp_I_RCCaseStatus]
	-- =============================================
	-- Author		:SHAILESH DESAI
	-- Create date	: 07/FEB/2019
	-- Description	: insert RCCaseStatus
	-- Parameters	: Exec [Beta_usp_I_RCCaseStatus]	
	-- =============================================
	
	@CaseMasterID INT = 0
    ,@EmploymentOATXNID INT = 0
    ,@RCTeamMemberID INT = 0
    ,@CaseStatusID INT = 0
    ,@Comment VARCHAR(500) = ''
    ,@CreatedOrModifiedBy INT = 0
    ,@CompanyID TINYINT=0
	
AS
BEGIN
	BEGIN TRY

	DECLARE @ID INT = 0 

	IF (NOT EXISTS (SELECT 1 FROM RCCaseMaster WITH (NOLOCK)
						WHERE CaseMasterID = @CaseMasterID
						))
			BEGIN
					INSERT INTO [dbo].RCCaseMaster(
								EmploymentOATXNID
								,RCTeamMemberID
								,CurrentCaseStatusID
								,CompanyID										
								)
							VALUES(
								@EmploymentOATXNID
								,@RCTeamMemberID
								,@CaseStatusID
								,@CompanyID
								)

					SET @ID = IDENT_CURRENT('RCCaseMaster')
		    END
			ELSE
				BEGIN
					UPDATE [dbo].RCCaseMaster
					   SET CurrentCaseStatusID = @CaseStatusID
					   WHERE CaseMasterID = @CaseMasterID
					   SET @ID = @CaseMasterID  
				END

		IF(@ID <> 0)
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
								@ID
								,@CaseStatusID
								,@Comment
								,@CreatedOrModifiedBy
								,GETDATE()
								,@CompanyID
								)								
				END 

		IF(@ID > 1)
			BEGIN
				EXEC Beta_usp_Insert_RCCaseStatus_Notification_ToUser @EmploymentOATXNID,@ID,@CreatedOrModifiedBy,@CompanyID		
			END
		

		SELECT @ID
		      
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

