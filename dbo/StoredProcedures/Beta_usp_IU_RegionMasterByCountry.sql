



CREATE PROCEDURE [Beta_usp_IU_RegionMasterByCountry]
-- =============================================
-- Author :Krutitur 
-- Create date	: 22/02/2023
-- Description	: Insert/update dbo.RegionMaster ByCountry
-- Parameters	: Exec [Beta_usp_IU_RegionMasterByCountry] 1,'WEST'
						
-- =============================================
-- Parameters for RegionMaster Table   
 @RegionID int =0 
,@RegionName varchar(50) = '""'
,@CountryID INT=0
,@CompanyID TINYINT=NULL

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
	
			/* ----- Insert into dbo.RegionMaster  Table    ---- */
			IF( @RegionID=0 OR
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.RegionMaster WITH(NOLOCK)
						WHERE RegionID = @RegionID
					)
				) 
			begin
			if( 
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.RegionMaster WITH(NOLOCK)
						WHERE RegionName = @RegionName and CountryID = @CountryID 
						and CompanyID = @CompanyID and RegionID not in (@RegionID)
					)
				) 
				BEGIN   ------------  Insert 
						INSERT INTO [dbo].[RegionMaster]
							 ([RegionName],CountryID,CompanyID )
						 VALUES(
							RTRIM(LTRIM( @RegionName)),@CountryID,@CompanyID 
							 )
						
						SET @ID = IDENT_CURRENT('RegionMaster')
					end 
					else begin
					set @ID = 0		   
					end
				END
			ELSE
				BEGIN

				if((select Count(*)  from RegionMaster where RegionName = RTRIM(LTRIM( @RegionName)) and CountryID=@CountryID and CompanyID=@CompanyID and RegionID not in(@RegionID) )  = 0)
				begin
							UPDATE [dbo].[RegionMaster]
							   SET RegionName = RTRIM(LTRIM( @RegionName))
									,CountryID=@CountryID
									,CompanyID=@CompanyID
							 WHERE RegionID= @RegionID
							 
							 SET @ID = @RegionID
				end 
				else 
				begin
				set @ID= 0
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

