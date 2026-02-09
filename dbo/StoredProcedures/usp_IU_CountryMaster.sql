CREATE PROCEDURE [usp_IU_CountryMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 18-01-2016
-- Description	: Insert/update dbo.CountryMaster
-- Parameters	: Exec [usp_IU_CountryMaster] 1,'test', 'TST'
						
-- =============================================
-- Parameters for CountryMaster Table   
 @CountryID int =0 
,@CountryName varchar(100) = NULL
,@CountryShortName varchar(3) = NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
	
			/* ----- Insert into dbo.CountryMaster  Table    ---- */
			IF( @CountryID=0 OR
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.CountryMaster WITH(NOLOCK)
						WHERE CountryID = @CountryID
					)
				) 
				BEGIN   ------------  Insert 
						INSERT INTO [dbo].[CountryMaster]
							 ([CountryName],CountryShortName )
						 VALUES(
							RTRIM(LTRIM( @CountryName)),
							RTRIM(LTRIM( @CountryShortName)) )
						
						SET @ID = IDENT_CURRENT('CountryMaster')
							   
				END
			ELSE
				BEGIN
							UPDATE [dbo].[CountryMaster]
							   SET CountryName = RTRIM(LTRIM( @CountryName))
									,CountryShortName =RTRIM(LTRIM(@CountryShortName))
							 WHERE CountryID= @CountryID
							 
							 SET @ID = @CountryID
				END	
     
			SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

