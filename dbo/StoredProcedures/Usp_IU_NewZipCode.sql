
CREATE PROCEDURE [Usp_IU_NewZipCode]
-- =============================================
-- Author:        Kunal Adhikari
-- Create date: 22 Feb 2023
-- Description:   Insert New ZipCode if not exists
-- EXEC  [dbo].[Usp_IU_NewZipCode] @CountryName = '' 
-- =============================================
      -- Add the parameters for the stored procedure here
      @ZipCode NVARCHAR(15) = NULL,
      @CityName VARCHAR(150) = NULL,
      @CountryName VARCHAR(100) = NULL,
      @StateName VARCHAR(150) = NULL,
      @Newlat NUMERIC(9, 6) = NULL,
      @Newlong NUMERIC(9, 6) = NULL
AS
BEGIN
      DECLARE @ID INT = 0, @CityID INT = 0, @StateID INT = 0, @CountryID int  = 0
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;
      
    -- Insert statements for procedure here
      BEGIN TRY
            IF @CountryName <> '' and  @CountryName IS NOT NULL
            BEGIN
                  SELECT  @CountryID = CountryID FROM dbo.CountryMaster WITH (NOLOCK) WHERE 	CountryName = @CountryName

                  IF (@StateName IS NOT NULL AND @StateName <> '') AND NOT EXISTS(SELECT 1 FROM StateMaster WITH(NOLOCK) WHERE StateName = @StateName AND CountryID = @CountryID)
                  BEGIN
                        DECLARE @initials varchar(250) = substring(@StateName,1,2)
                        
                        INSERT INTO StateMaster
                        (
                              StateName,
                              StateShortName,
                              CountryID 
                        )
                        VALUES
                        (
                              @StateName,
                              @initials,
                              @CountryID 
                        )
                        SELECT @StateID = IDENT_CURRENT('StateMaster')
                  END
                  ELSE
                  BEGIN
                        SELECT @StateID = StateID FROM StateMaster WITH(NOLOCK) WHERE StateName = @StateName AND CountryID = @CountryID
                  END

                  IF (@CityName IS NOT NULL AND @CityName <> '') AND
                  NOT EXISTS(SELECT 1 FROM CityMaster WITH(NOLOCK) WHERE CityName = @CityName AND StateID = @StateID)
                  BEGIN
                        INSERT INTO CityMaster
                        (
                              CityName,
                              StateID 
                        )
                        VALUES
                        (
                              @CityName,
                              @StateID 
                        )
                        SELECT @CityID = IDENT_CURRENT('CityMaster')
                  END
                  ELSE
                  BEGIN
                        SELECT @CityID = CityID FROM CityMaster WITH(NOLOCK) WHERE CityName = @CityName AND StateID = @StateID
                  END

                  IF @CityID > 0
                  BEGIN
                        IF NOT EXISTS(SELECT 1 FROM ZipCodeMaster WITH(NOLOCK) WHERE ZipCode = @ZipCode AND CityID = @CityID)
                        BEGIN
                              INSERT INTO ZipCodeMaster
                              (
                                    ZIPCode
                                    ,CityID
                                    ,Latitude
                                    ,Longitude
                                     
                                    
                              )
                              VALUES
                              (
                                    @ZipCode
                                    ,@CityID
                                    ,@Newlat
                                    ,@Newlong
                                    
                                    
                              )

                              --Added Logic for ZipCode create Log Entry Here

                              SELECT @ID = IDENT_CURRENT('ZipCodeMaster')


                        END
                        ELSE
                        BEGIN
                              SELECT @ID = ZIPCodeID FROM ZipCodeMaster WITH(NOLOCK) WHERE ZipCode = @ZipCode AND CityID = @CityID
                        END
                  END
            END

            --SELECT @ID
      END TRY
      BEGIN CATCH
            EXEC dbo.Usperrorhandling
            --SELECT 0
      END CATCH   
      SET NOCOUNT OFF;
END

GO

