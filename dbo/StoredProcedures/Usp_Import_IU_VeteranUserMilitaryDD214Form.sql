

CREATE PROCEDURE [Usp_Import_IU_VeteranUserMilitaryDD214Form]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 17-02-2017
	-- Description	: Insert or update VeteranUserMilitaryDD214Form for individual 
	-- Parameters	: Exec [Usp_Import_IU_VeteranUserMilitaryDD214Form]
	-- Updated by	: 
	-- =============================================
 
	@VeteranUserID INT = 0 
	,@DocumentName varchar(300) = ''
    ,@DocumentType varchar(255) = ''
    ,@DocumentExtension varchar(10) = ''
    ,@DocumentContent varbinary(max) = NULL
		
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @VeteranUserMilitaryServiceID INT = 0 

		IF @VeteranUserMilitaryServiceID=0 OR @VeteranUserMilitaryServiceID IS NULL
			SELECT @VeteranUserMilitaryServiceID=VeteranUserMilitaryServiceID 
				FROM VeteranUserMilitaryService WITH (NOLOCK)
				WHERE   UserID =@VeteranUserID
		 

			IF (@DocumentContent IS NOT NULL AND @VeteranUserMilitaryServiceID<>0 AND @VeteranUserMilitaryServiceID IS NOT NULL)
				BEGIN
					IF ( NOT EXISTS ( SELECT 1 FROM VeteranUserMilitaryDD214Form WITH (NOLOCK)
								WHERE VeteranUserMilitaryServiceID = @VeteranUserMilitaryServiceID 								
						))
						BEGIN
 							INSERT INTO [dbo].[VeteranUserMilitaryDD214Form]
								   (
									VeteranUserMilitaryServiceID
									 ,DocumentName
									 ,DocumentType
									 ,DocumentExtension
									 ,DocumentContent
								   )
							 VALUES
								   (@VeteranUserMilitaryServiceID 
									 ,@DocumentName
									 ,@DocumentType
									 ,@DocumentExtension
									 ,@DocumentContent
								   )
 
						END
					ELSE
						BEGIN
							UPDATE [dbo].[VeteranUserMilitaryDD214Form]
							   SET  DocumentName = @DocumentName
								,DocumentType = @DocumentType
								,DocumentExtension = @DocumentExtension
								,DocumentContent = @DocumentContent
							WHERE  VeteranUserMilitaryServiceID = @VeteranUserMilitaryServiceID
					END
			END
	 
		--SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

