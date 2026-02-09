

CREATE PROCEDURE [Beta_usp_IU_IncentiveActionTxn]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update IncentiveActionTxn for individual 
/*
Parameters	: Exec [Usp_IU_IncentiveActionTxn] 
					@IncentiveActionTxnID=1
					,@IncentiveID=	1
					,@ActionID=	4
					,@IncentiveAmount=	0.00
*/
-- =============================================
	@IncentiveActionTxnID INT = 0
	,@IncentiveID INT = 0
	,@ActionID INT = 0
	,@IncentiveAmount NUMERIC(10, 2) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@IncentiveID <> 0
				AND @IncentiveID IS NOT NULL
				AND @ActionID <> 0
				AND @ActionID IS NOT NULL
				AND EXISTS (
						SELECT 1
						FROM IncentiveMaster WITH (NOLOCK)
						WHERE IncentiveID = @IncentiveID
						)
				AND EXISTS (
						SELECT 1
						FROM ActionMaster WITH (NOLOCK)
						WHERE ActionID = @ActionID
						)
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM IncentiveActionTxn WITH (NOLOCK)
						WHERE IncentiveActionTxnID = @IncentiveActionTxnID
						)
					)
			BEGIN
				INSERT INTO [dbo].IncentiveActionTxn (
					IncentiveID
					,ActionID
					,IncentiveAmount
					,CompanyID 
					)
				VALUES (
					@IncentiveID
					,@ActionID
					,@IncentiveAmount
					,@CompanyID 
					)

				SET @ID = IDENT_CURRENT('IncentiveActionTxn')
			END
			ELSE
			BEGIN
				UPDATE [dbo].IncentiveActionTxn
				SET IncentiveID = @IncentiveID
					,ActionID = @ActionID
					,IncentiveAmount = @IncentiveAmount					
					,CompanyID=@CompanyID
				WHERE IncentiveActionTxnID = @IncentiveActionTxnID

				SET @ID = @IncentiveActionTxnID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

