



CREATE PROCEDURE [Beta_usp_IU_CountryMasterByCountry]
-- =============================================
-- Author		: Kruti Tur
-- Create date	: 22/02/2023
-- Description	: Insert/update dbo.CountryMaster
-- Parameters	: Exec [Beta_usp_IU_CountryMasterByCountry] 1,'test', 'TST'
						
-- =============================================
-- Parameters for CountryMaster Table   
 @CountryID int =0 
,@CountryName varchar(100) = NULL
,@CountryShortName varchar(3) = NULL
,@CompanyID TINYINT=NULL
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
				BEGIN 
				if (NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.CountryMaster WITH(NOLOCK)
						WHERE [CountryName] = @CountryName
						and CountryShortName = @CountryShortName
						--and CompanyID = @CompanyID
					)
					)
				begin
				  ------------  Insert 
					INSERT INTO [dbo].[CountryMaster]
						 ([CountryName],CountryShortName ,CompanyID)
					 VALUES(
						RTRIM(LTRIM( @CountryName)),
						RTRIM(LTRIM( @CountryShortName)) ,@CompanyID)
					
					SET @ID = IDENT_CURRENT('CountryMaster')
					end 
					else 
					begin
					set @ID = 0
					end 		   
				END
			ELSE
				BEGIN

				if ((select count(*) CountryID from CountryMaster where CountryName = RTRIM(LTRIM( @CountryName)) and CountryShortName =RTRIM(LTRIM(@CountryShortName)) and CountryID not in (@CountryID) )=0 )
				begin
					UPDATE [dbo].[CountryMaster]
					   SET CountryName = RTRIM(LTRIM( @CountryName))
							,CountryShortName =RTRIM(LTRIM(@CountryShortName))
							,CompanyID=@CompanyID
					 WHERE CountryID= @CountryID 				 
					 SET @ID = @CountryID
					 end 
					 else
					 begin
					 set @ID = 0
					 end
				END	
     
			SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

