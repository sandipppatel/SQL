

CREATE PROCEDURE [Usp_IU_IncentiveConfirmationTxn]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 08-04-2016
	-- Description	: Insert or update IncentiveConfirmationTxn  
	-- Parameters	: Exec [Usp_IU_IncentiveConfirmationTxn] 
	-- =============================================
	@SelectionIDs VARCHAR(MAX) = NULL
	,@UserID INT = 0
	,@IsApproved BIT = 0
	,@IsPaid BIT = 0
	,@CreatedOrModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@SelectionIDs <> ''
				AND @SelectionIDs IS NOT NULL
				AND @UserID <> 0
				AND @UserID IS NOT NULL
				AND @CreatedOrModifiedBy <> 0
				AND @CreatedOrModifiedBy IS NOT NULL
				)
			DECLARE @tblSelectionID TABLE (
				rowId INT
				,SelectionID INT
				)
		DECLARE @min INT
		DECLARE @max INT
		DECLARE @SelectionID INT

		INSERT INTO @tblSelectionID
		SELECT *
		FROM DelimitedSplit8K(@SelectionIDs, ',')

		DELETE
		FROM @tblSelectionID
		WHERE SelectionID = 0
			OR SelectionID IS NULL

		
		SELECT @min = MIN(rowid)
			,@max = MAX(rowid)
		FROM @tblSelectionID

		

		WHILE (@min <= @max)
		BEGIN
			SELECT @SelectionID = SelectionID
				FROM @tblSelectionID
				WHERE rowId = @min	
				IF (
						NOT EXISTS (
							SELECT 1
							FROM IncentiveConfirmationTxn WITH (NOLOCK)
							WHERE SelectionID = @SelectionID
							)
						)
				BEGIN
					INSERT INTO [dbo].IncentiveConfirmationTxn (
						SelectionID
						,UserID
						,IsApproved
						,IsPaid
						,CreationBy
						)
					VALUES (
						@SelectionID
						,@UserID
						,@IsApproved
						,@IsPaid
						,@CreatedOrModifiedBy
						)

					
				END
				ELSE
				BEGIN
					UPDATE [dbo].IncentiveConfirmationTxn
					SET  UserID = @UserID
						,IsApproved = @IsApproved
						--,IsPaid = @IsPaid
						,ModificationDate = GETDATE()
						,ModificationBy = @CreatedOrModifiedBy
					WHERE SelectionID = @SelectionID
				END
			
			 SET @min = @min + 1
		END

		 SELECT 1 AS SUCCESS
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

