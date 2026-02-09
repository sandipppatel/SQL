CREATE PROCEDURE [usp_IU_AddressMaster_SP]
-- =============================================
-- Author		: nikita
-- Create date	: 06-10-2015
-- Description	: Insert/update AddressMaster
-- Parameters	: Exec [usp_IU_AddressMaster]  'Somerset New Jersey',NULL,'08873',1
-- Revised : Brijesh,02/11/2022, encreased zipcode length 8 to 10
-- Revised : Brijesh,23/11/2022, Added new param companyid,countryid and cityid.
/*
History
-------	
Author			Date			Description
-----------------------------------------------------
Suchit Khunt	10-02-2023		Zipcode NULL condition added
*/
-- =============================================
-- Add the parameters for the stored procedure here		
@Address1  VARCHAR(200) = NULL,
@Address2  VARCHAR(200) = NULL,
@ZIPCode   NVARCHAR(10)  = NULL,
@ZIPCodeID INT          = 0,
@AddressID INT          = 0,
@CompanyID INT          = 0,
@CountryID INT          = 0,
@CityID INT          = 0,
@ID        INT OUTPUT
AS
     BEGIN
         BEGIN TRY 
             -- SET NOCOUNT ON added to prevent extra result sets from 
             SET NOCOUNT ON; 

             --DECLARE @ZIPCodeID INT=0  -- comment this line
     --        IF(@ZIPCodeID <> 0 OR @ZIPCodeID IS NOT  NULL)
     --            BEGIN
     --                SELECT TOP 1 @ZIPCodeID = zipcodeid
     --                FROM TalentArbor.dbo.zipcodemaster WITH (nolock)
     --                WHERE zipcode = RTRIM(LTRIM(@ZIPCode));
     --            END
				 --ELSE 
				 --BEGIN
					--SET @ZIPCodeID=0
				 --END
				 --IF(@ZIPCodeID = 0 OR @ZIPCodeID IS NULL)
     --            BEGIN
     --                SELECT TOP 1 @ZIPCodeID = zipcodeid
     --                FROM zipcodemaster WITH (nolock)
     --                WHERE zipcode = RTRIM(LTRIM(@ZIPCode));
     --            END;
	 --DECLARE @id INT

				    DECLARE @CityName VARCHAR(100),@StateName VARCHAR(100),@Stateid INT,@stateshortname VARCHAR(3),@statecode tinyint
                     
					 		IF @CountryID IS NULL OR @CountryID='' OR @CountryID =0
							BEGIN
							SET @CountryID=1
							END
					 IF @ZIPCode IS NULL OR @ZIPCode=''
					 BEGIN
					  SET @zipcodeid = NULL
					 END
					 ELSE 
					 BEGIN
					 SELECT TOP 1 @CityName=CM.CityName,@StateName =SM.StateName,@stateshortname=StateShortName FROM TalentArbor.dbo.ZipCodeMaster ZM WITH (nolock) 
					 INNER JOIN TalentArbor.dbo.CityMaster CM WITH (NOLOCK) ON ZM.CityID=CM.CityID
                     INNER JOIN TalentArbor.dbo.StateMaster SM WITH (NOLOCK) ON SM.StateID=CM.StateID
					 INNER JOIN TalentArbor.dbo.COuntryMaster CMM WITH(NOLOCK) ON CMM.Countryid=SM.Countryid
					 WHERE ZM.ZIPCode=@ZIPCode
					-- AND CMM.CountryName='India'

					 IF NOT EXISTS(SELECT 1 FROM StateMaster WITH(NOLOCK) WHERE StateName=@StateName)					 
					 BEGIN
					     INSERT INTO StateMaster(StateName,Countryid,stateshortname)
						 VALUES(@StateName,1,@StateShortName)
						 SET @Stateid=IDENT_CURRENT('StateMaster')
					 END
					 ELSE
					 BEGIN
						SET @Stateid=(SELECT top 1 Stateid FROm StateMaster WITH(NOLOCK) WHERE StateName=@Statename)
					 END

					 IF NOT EXISTS(SELECT 1 FROM CityMaster WITH(NOLOCK) WHERE CityName=@CityName)					 
					 BEGIN
					     INSERT INTO CityMaster(CityName,StateID)
						 VALUES(@CityName,@Stateid)
						 SET @Cityid=IDENT_CURRENT('CityMaster')
					 END
					 ELSE
					 BEGIN
						SET @Cityid=(SELECT top 1 Cityid FROm CityMaster  WITH(NOLOCK) WHERE CityName=@CityName)
					 END

					 IF NOT EXISTS (SELECT 1 FROM ZipcodeMaster WITH(NOLOCK) WHERE zipcode=@ZIPCode)
					 BEGIN
						INSERT INTO ZipcodeMaster (ZIPCode,CityID)
						VALUES(@ZIPCode,@CityID)
						SET @zipcodeid=IDENT_CURRENT('ZIPCodeMaster')
					 END
					 ELSE 
					 BEGIN
					     SET @zipcodeid=(SELECT top 1 zipcodeid from ZipcodeMaster WITH(NOLOCK) WHERE Zipcode=@Zipcode)
					 END
					 END
					 

				 --IF (@CityID IS NULL OR @CityID = 0) AND @ZIPCodeID <> 0
				 -- SET @CityID = (SELECT TOP 1 CityID FROM ZipCodeMaster WITH (nolock)
     --                WHERE ZIPCodeID = @ZIPCodeID);

				 --IF (@CountryID IS NULL OR @CountryID = 0) AND @ZIPCodeID <> 0
					--SET @CountryID = (SELECT TOP 1 SM.CountryID FROM ZipCodeMaster ZM WITH (nolock) 
					-- INNER JOIN CityMaster CM WITH (NOLOCK) ON ZM.CityID=CM.CityID
     --                INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID=CM.StateID
					-- WHERE ZIPCodeID = @ZIPCodeID
					-- )
             SET @ID = @AddressID;

			-- SELECT @zipcodeid
             IF(@ZIPCodeID > 0)
                 BEGIN 
                     IF(@AddressID = 0
                        OR NOT EXISTS
                       (
                           SELECT 1
                           FROM [AddressMaster] WITH (NOLOCK)
                           WHERE AddressID = @AddressID
                       )) 
                     --insert 
                         BEGIN
                             INSERT INTO [dbo].[AddressMaster]
                             ([address1],
                              [address2],
                              [zipcodeid]
							--  [CompanyID]
							  --[CountryID],
							 -- [CityID]
                             )
                             VALUES
                             (RTRIM(LTRIM(@Address1)),
                              RTRIM(LTRIM(@Address2)),
                              @zipcodeid
							 -- @CompanyID
							 -- @CountryID,
							 -- @CityID
                             );
                             SET @ID = IDENT_CURRENT('AddressMaster');
                         END 
                             --update 
                             ;
                     ELSE
                         BEGIN
                             UPDATE [dbo].[AddressMaster]
                               SET
                                   [address1] = RTRIM(LTRIM(@Address1)),
                                   [address2] = RTRIM(LTRIM(@Address2)),
                                   [zipcodeid] = @zipcodeid
								   --[CompanyID] = @CompanyID
								   --[CountryID] = @CountryID,
								   --[CityID] = @CityID
                             WHERE addressid = @AddressID;
                             SET @ID = @AddressID;
                         END;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

