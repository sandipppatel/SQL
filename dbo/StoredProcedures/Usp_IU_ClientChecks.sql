
CREATE PROCEDURE [Usp_IU_ClientChecks]
	-- =============================================
	-- Author		: Nehal T
	-- Create date	: 25-Aug-17
	-- Description	: Insert or update ClientChecks for individual 
	/*Parameters	: Exec [Usp_IU_ClientChecks] 
*/
	-- =============================================
	@ClientCheckID INT = 0
	,@ClientID INT = 0
	,@CheckID INT = 0	
	,@Summary VARCHAR(2000) = NULL
	,@BackgroundAgency VARCHAR(1000) = NULL
	,@IsESignAcceptable BIT = 0
	,@IMPComplianceNotes VARCHAR(MAX) = NULL
	,@CreatedOrModifiedBy INT = 0
	,@TypeOfCheckID INT = 0
	,@TypeOfCheck VARCHAR(2000) = ''
	,@TOCSummary VARCHAR(MAX) = NULL
	,@ClientDivisionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		If (@ClientDivisionID = 0)
		BEGIN
			Set @ClientDivisionID = NULL;
		END

		IF (
				@CheckID <> 0
				AND @CheckID IS NOT NULL
				AND @ClientID <> 0
				AND @ClientID IS NOT NULL				
				)
		BEGIN
			IF (@ClientCheckID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM ClientChecks WITH (NOLOCK)
						WHERE ClientCheckID = @ClientCheckID
						)
					)
			BEGIN
				INSERT INTO [dbo].ClientChecks (					
					ClientID
					,CheckID
					,Summary
					,BackgroundAgency
					,IsESignAcceptable
					,IMPComplianceNotes
					,CreatedBy
					,CreatedDate
					,ClientDivisionID
					)
				VALUES (					
					 @ClientID
					,@CheckID
					,@Summary
					,@BackgroundAgency
					,@IsESignAcceptable
					,@IMPComplianceNotes
					,@CreatedOrModifiedBy
					,GETDATE()
					,@ClientDivisionID
					)

				SET @ID = IDENT_CURRENT('ClientChecks')

			END
			ELSE
			BEGIN
				UPDATE [dbo].ClientChecks
				SET ClientID = @ClientID
					,CheckID = @CheckID
					,Summary = @Summary
					,BackgroundAgency = @BackgroundAgency
					,IsESignAcceptable = @IsESignAcceptable
					,IMPComplianceNotes = @IMPComplianceNotes
					,ModifiedBy = @CreatedOrModifiedBy
					,ModifiedDate = GETDATE()
					,ClientDivisionID = @ClientDivisionID
				WHERE ClientCheckID = @ClientCheckID 

				SET @ID = @ClientCheckID 
			END
		END

		IF(@ID <> 0)
			BEGIN
				IF(NOT EXISTS(SELECT 1 FROM TypesOfChecks WITH(NOLOCK) WHERE ClientCheckID=@ID))
					BEGIN
							IF (@TypeOfCheckID=0 OR
						NOT EXISTS (
							SELECT 1
							FROM TypesOfChecks WITH (NOLOCK)
							WHERE TypeOfCheckID = @TypeOfCheckID
							)
						)
							BEGIN
								INSERT INTO [dbo].TypesOfChecks (							
									ClientCheckID
									,TypeOfCheck
									,TOCSummary
									,CreatedBy
									,CreatedDate
									)
								VALUES (
									 @ID
									,ISNULL(@TypeOfCheck,'-')
									,@TOCSummary
									,@CreatedOrModifiedBy
									,GETDATE()
									)
								END
						END
				ELSE
					BEGIN						
						SELECT @TypeOfCheckID=TypeOfCheckID FROM TypesOfChecks WITH(NOLOCK) WHERE ClientCheckID=@ID and TypeOfCheckID = @TypeOfCheckID


						IF (@TypeOfCheck IS NULL OR @TypeOfCheck = '') AND @TypeOfCheckID <> 0
						BEGIN
							DELETE FROM TypesOfChecks WHERE TypeOfCheckID = @TypeOfCheckID AND ClientCheckID = @ID
						END

						UPDATE TypesOfChecks 
							SET ClientCheckID = @ID
								,TypeOfCheck = ISNULL(@TypeOfCheck,'-')
								,TOCSummary = @TOCSummary
								,ModifiedBy = @CreatedOrModifiedBy
								,ModifiedDate = GETDATE()
						WHERE TypeOfCheckID=@TypeOfCheckID 
					END

					
			END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

