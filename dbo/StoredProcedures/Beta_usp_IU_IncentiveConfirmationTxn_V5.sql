




CREATE PROCEDURE [Beta_usp_IU_IncentiveConfirmationTxn_V5]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 16-09-2019
-- Description	: Insert or update IncentiveConfirmationTxn  
-- Parameters	: Exec [Beta_usp_IU_IncentiveConfirmationTxn] 
-- =============================================
@SelectionID INT= 0
,@UserID INT = 0
,@IsApproved BIT = 0
,@IsPaid BIT = 0
,@CreatedOrModifiedBy INT = 0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT=0;

			SELECT @ID=IncentiveConfirmationTxnID
			FROM IncentiveConfirmationTxn WITH (NOLOCK)
			WHERE SelectionID = @SelectionID AND UserID=@UserID AND CompanyID=@CompanyID

			IF @ID=0
				BEGIN
					INSERT INTO [dbo].IncentiveConfirmationTxn (
						SelectionID
						,UserID
						,IsApproved
						,IsPaid
						,CreationBy
						,CompanyID
					)
					VALUES (
						@SelectionID
						,@UserID
						,@IsApproved
						,@IsPaid
						,@CreatedOrModifiedBy
						,@CompanyID
					)
					SET @ID =  IDENT_CURRENT('IncentiveConfirmationTxn') 
					SELECT @ID
				END
			ELSE
				BEGIN
					UPDATE [dbo].IncentiveConfirmationTxn
					SET  UserID = @UserID
						,IsApproved = @IsApproved							
						,ModificationDate = GETDATE()
						,ModificationBy = @CreatedOrModifiedBy
					WHERE SelectionID = @SelectionID AND UserID=@UserID AND CompanyID=@CompanyID
					SELECT @ID
				END
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

