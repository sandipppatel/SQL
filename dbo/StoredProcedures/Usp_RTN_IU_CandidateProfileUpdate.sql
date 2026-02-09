
-- =============================================
CREATE PROCEDURE [Usp_RTN_IU_CandidateProfileUpdate]

/*
Author		: Sandip Patel
Created On	: 05/01/2018
Description	: Update the candidate profile. 
Parameters	:
			EXEC  [dbo].[Usp_RTN_IU_CandidateProfileUpdate]
				//Will provide you param soon	
-- Revised - Toseef - 07/04/2023 - Added output parameter Country CAB-9157	
*/

---- Add the parameters for the stored procedure here		
--DECLARE 
@CandidateID INT          =  0,  --1241124,
@FirstName   VARCHAR(50)  =  NULL,--'Firstdghh',
@LastName    VARCHAR(50)  = NULL,--'Lastfgy',
@Email       VARCHAR(255) = NULL,--'kapilkumar@rangam.com',
@Mobile      VARCHAR(15)  = NULL,--'121212121212',
@Address1    VARCHAR(200) = NULL,--'Test again',
@ZIPCode     NVARCHAR(10) = NULL,--'10005'
@CountryID   INT          = 1,
@ProfileUrl   NVARCHAR(500) = NULL, --'test url',
@IsOn Bit = 1,
@Birthdate    DATETIME      = NULL,
@IsIdentifor BIT = 0

AS
     BEGIN
         BEGIN TRY
             
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0,  @CreatedOrModifiedBy INT = (SELECT TOP 1 UserID
								FROM USerMaster
								WHERE DisplayUserName = 'RTN')
	
             , @AddressID INT= 0, @IsRAR BIT= 0;
             --add/update CandidateMaster
			  IF @ZIPCode IS NOT NULL AND @ZIPCode <> '' and @CandidateID > 0 
               BEGIN
				 IF NOT EXISTS (Select 1 from dbo.ZipcodeMaster Where Zipcode = @ZIPCode)
				 BEGIN
				  SELECT *, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
						FROM DBO.UDF_GetSPStatusAndMessage(0, 10);
				 RETURN ;
				 END  
			 END

         IF (@CountryID = 0 OR @CountryID = '') AND @ZIPCode IS NOT NULL AND @ZIPCode <> ''
            BEGIN
                SET @CountryID = ( SELECT TOP 1 SM.CountryID 
                    FROM ZIPCodeMaster ZM  WITH (NOLOCK)
                    LEFT OUTER JOIN dbo.CityMaster AS CITYM ON CITYM.CityID = ZM.CityID
                    LEFT OUTER JOIN dbo.StateMaster AS SM ON SM.StateID = CITYM.StateID
                    WHERE ZM.ZIPCode= @ZIPCode
                )
            END;

		BEGIN TRANSACTION;
             IF @Email IS NOT NULL AND @Email <> '' and @CandidateID > 0 
                 BEGIN
                      
				----------- Update record
				UPDATE [dbo].[CandidateMaster]
				SET 
				    FirstName = RTRIM(LTRIM(@FirstName))
					--,MiddleName = RTRIM(LTRIM(@MiddleName))
					,LastName = RTRIM(LTRIM(@LastName))
					--,SSN = RTRIM(LTRIM(@SSN))
					,Birthdate = @Birthdate
					,Email = RTRIM(LTRIM(LOWER(@Email)))
					--,VerifiedByEmail = @VerifiedByEmail
					,ProfileUpdatedOn = GETDATE()
					--,Home = @Home
					,Mobile = @Mobile
					--,WORK = @Work
					--,WorkExt = @Extension
					--,Fax = @Fax					
					,ModifiedBy = @CreatedOrModifiedBy
					,ModifiedDate = GETDATE()
					,IsRAR = @IsRAR
                    ,CountryID = @CountryID
				WHERE CandidateID = @CandidateID
 

			   DECLARE @ZIPCodeID INT=0 

				SELECT TOP 1 @ZIPCodeID = zipcodeid FROM   zipcodemaster WITH (nolock) WHERE  zipcode = RTRIM(LTRIM(@ZIPCode)) 

				IF( @ZIPCodeID <> 0 ) 
				  BEGIN 
					 --IF( @AddressID = 0 ) --- Comment by Sandip patel on 01022016
					 IF @AddressID = 0 OR @AddressID IS NULL 
					   BEGIN
						  SELECT @AddressID =  AddressID  FROM CandidateContactTxn WITH (NOLOCK)
                                   WHERE CandidateID = @CandidateID
						 

					   END 
					 IF (NOT EXISTS (SELECT 1 FROM [AddressMaster] WITH(NOLOCK) WHERE  AddressID = @AddressID  )) 
					 --insert 
					   BEGIN 
						  INSERT INTO [dbo].[AddressMaster] 
								    ([address1], 
									[zipcodeid]) 
						  VALUES      ( RTRIM(LTRIM(@Address1)), 
									 @ZIPCodeID ) 

						  SET @ID=IDENT_CURRENT('AddressMaster') 
					   END 
					 --update 
					 ELSE 
					   BEGIN 
					  
						  UPDATE [dbo].[AddressMaster] 
						  SET    [address1] = RTRIM(LTRIM(@Address1)), 
							    [zipcodeid] = @ZIPCodeID 
						  WHERE  addressid = @AddressID 
					    

						  SET @ID=@AddressID 
					   END 

					    
                             IF(@ID <> 0
                                AND @ID IS NOT NULL
                                AND NOT EXISTS
                               (
                                   SELECT 1
                                   FROM CandidateContactTxn WITH (NOLOCK)
                                   WHERE CandidateID = @CandidateID
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].[CandidateContactTxn]
                                     ([AddressID],
                                      [CandidateID]
                                     )
                                     VALUES
                                     (@ID,
                                      @CandidateID
                                     );
                                 END;
                             ELSE IF @ID <> 0
                                AND @ID IS NOT NULL
                                 BEGIN
						   
                                     UPDATE [dbo].[CandidateContactTxn]
                                       SET
                                           [AddressID] = @ID
                                     WHERE CandidateID = @CandidateID;
                                 END;
				    END;

				     IF @CandidateID > 0
                         BEGIN
                             --UPDATE CANDIDATEPORTAL
                             IF EXISTS
                             (
                                 SELECT 1
                                 FROM CandidatePortal WITH (NOLOCK)
                                 WHERE CandidateID = @CandidateID
                             )
                                 BEGIN  ----- Select * from [CandidatePortal]
							 UPDATE  [DBO].[CandidatePortal]
								SET ProfileUrl = @ProfileUrl
								Where CANDIDATEID = @CandidateID
                                 END;
						  ELSE
						   BEGIN
							  INSERT INTO [DBO].[CandidatePortal]
								 (PortalName,
								  PortalNameID,
								  CANDIDATEID,
								  CreatedDate,
								  CreatedBy, 
								  ProfileUrl
								 )
                                     VALUES
								 ('RTN',
								  21,
								  @CandidateID,
								  GETDATE(),
								  @CreatedOrModifiedBy,
								  @ProfileUrl
								 );
						   END

						   IF @IsOn = 0
							 BEGIN
							   UPDATE CandidateNotificationOnOff
									   SET  [IsOn]  = @IsOn,
										    [OffDatetime] = GETDATE(),
											[IsIdentifor] = @IsIdentifor
									   WHERE CandidateId = @CandidateId
							 END
						  ELSE IF @IsOn = 1
							 BEGIN
							 UPDATE CandidateNotificationOnOff
									   SET  [IsOn]  = @IsOn,
										    [ONDatetime] = GETDATE(),
											[IsIdentifor] = @IsIdentifor
									   WHERE CandidateId = @CandidateId
							 END
                         END;

                 END;
             ELSE
                 BEGIN
                     SELECT *, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
                     FROM DBO.UDF_GetSPStatusAndMessage(0, 165);
                 END;
             COMMIT TRANSACTION;
		   IF @@TRANCOUNT = 0  
			 BEGIN
                     SELECT *, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
                     FROM DBO.UDF_GetSPStatusAndMessage(1, 17);
			 END 
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRANSACTION;
                 END;
			  SELECT *, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
				    FROM DBO.UDF_GetSPStatusAndMessage(0, 165);
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

