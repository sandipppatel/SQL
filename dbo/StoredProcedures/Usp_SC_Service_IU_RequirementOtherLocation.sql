
CREATE PROCEDURE[Usp_SC_Service_IU_RequirementOtherLocation]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 08 DEC 2022
-- Description: Create requirement from read xml file from fieldglass and WorkDay

-- =============================================
-- Add the parameters for the stored procedure here	
@AddressLine VARCHAR(150) = NULL,
@Zipcode VARCHAR(20) = NULL,
@CityName VARCHAR(50) = NULL,
@StateName VARCHAR(50) = NULL,
@CountryName VARCHAR(50) = NULL,
@RequirementID INT=NULL
AS
     BEGIN
         BEGIN TRY
            SET NOCOUNT ON;
            DECLARE @Cnt INT= 0, @ID INT;
            			 
			DECLARE @CompanyID INT=1
			DECLARE @CreatedBy INT=1
			DECLARE @StatusID INT=1 -- set open


			
			DECLARE @AddressID INT=0
			DECLARE @CountryID INT=0
			DECLARE @ZipcodeID INT=0
			DECLARE @CityID INT=0		

			DECLARE @CountryShortName VARCHAR(50)='US'
			
			IF(@CountryName IS NULL)
				BEGIN
					SET @CountryName='United States of America'
				END			
			
			IF(@CountryName='United States of America')
				BEGIN
					set @CountryShortName='US'
				END
			ELSE IF(@CountryName='United Kingdom')
				BEGIN
					set @CountryShortName='UK'
				END
			ELSE IF(@CountryName='Ireland')
				BEGIN
					set @CountryShortName='IE'
				END
			ELSE IF(@CountryName='Costa Rica')
				BEGIN
					set @CountryShortName='CR'
				END
		--select @CountryShortName
			 IF(@RequirementID>0)
				BEGIN
					
					IF (LEN(@ZIPCode)!=5 AND LEN(@ZIPCode)>0)
						BEGIN
							DECLARE @Len int							
							SET @Len=5-LEN(@ZIPCode)
							SET @ZIPCode=concat(REPLICATE('0', @Len),@ZIPCode);
						END

					IF(@ZIPCodeID = 0)
						BEGIN
							SELECT TOP 1 @ZIPCodeID = ZM.zipcodeid
							FROM zipcodemaster ZM WITH (nolock)															
							inner join [dbo].[vw_SC_ZIPCodeMasterDetail] aa
								ON aa.Zipcode=zm.Zipcode								
							WHERE zm.zipcode = RTRIM(LTRIM(@Zipcode))
							AND AA.CountryShortname =@CountryShortName
							AND CityName=@CityName
						END;
					
					IF (@CityID IS NULL OR @CityID = 0) AND @ZIPCodeID <> 0
						BEGIN
							SET @CityID = (SELECT TOP 1 CityID FROM ZipCodeMaster WITH (nolock)
							WHERE ZIPCodeID = @ZIPCodeID);
						END

					IF (@CountryID IS NULL OR @CountryID = 0) AND @ZIPCodeID <> 0
						BEGIN
							SET @CountryID = (SELECT TOP 1 SM.CountryID FROM ZipCodeMaster ZM WITH (nolock) 
								INNER JOIN CityMaster CM WITH (NOLOCK) ON ZM.CityID=CM.CityID
								INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID=CM.StateID
								WHERE ZIPCodeID = @ZIPCodeID)
						END
             
					
					SELECT @AddressID=ROL.AddressID FROM RequirementOtherLocation ROL WITH(NOLOCK)
						INNER JOIN AddressMaster AM WITH(NOLOCK) 
							ON AM.AddressID=ROL.AddressID 
						WHERE AM.ZIPCodeID=@ZIPCodeID AND ROL.RequirementID=@RequirementID

                    IF(@ZIPCodeID>0 )
						BEGIN
							IF(@AddressID = 0 OR NOT EXISTS(SELECT 1 FROM [AddressMaster] WITH (NOLOCK) WHERE AddressID = @AddressID)) 
								BEGIN
									 INSERT INTO [dbo].[AddressMaster]
									 ([address1],
									  [address2],
									  [zipcodeid],
									  [CompanyID],
									  [CountryID],
									  [CityID]
									 )
									 VALUES
									 (RTRIM(LTRIM(@AddressLine)),
									  NULL,
									  @ZIPCodeID,
									  @CompanyID,
									  @CountryID,
									  @CityID
									 );
									 SET @AddressID = IDENT_CURRENT('AddressMaster');
									 IF NOT EXISTS (SELECT 1 FROM RequirementOtherLocation WITH (NOLOCK) WHERE RequirementID = @RequirementID and AddressID = @AddressID)
 										BEGIN
											INSERT INTO  RequirementOtherLocation(AddressID,StatusID,RequirementID,CompanyID)
											VALUES(@AddressID,@StatusID,@RequirementID,@CompanyID)
										END
								END
							ELSE
								BEGIN
									 UPDATE [dbo].[AddressMaster]
									   SET
										   [address1] = RTRIM(LTRIM(@AddressLine)),
										   --[address2] = RTRIM(LTRIM(@Address2)),
										   [zipcodeid] = @ZIPCodeID,
										   [CompanyID] = @CompanyID,
										   [CountryID] = @CountryID,
										   [CityID] = @CityID
									 WHERE addressid = @AddressID;
									 
								END;
						END;
				END

			
			select @RequirementID
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

