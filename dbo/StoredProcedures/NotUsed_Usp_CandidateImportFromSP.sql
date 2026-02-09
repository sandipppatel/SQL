CREATE PROCEDURE [NotUsed_Usp_CandidateImportFromSP]

/*
-- =============================================
Author		: Sandip Patel
Created On	: 05/Oct/2020
Description	: Import the candidate profile from SourcePros. 
Parameters	: EXEC [dbo].[Usp_CandidateImportFromSP]
--Select * from  SourceAbled.dbo.CandidateMigrateTxn
--Select Top 100 * from CandidateMAster WITH(NOLOCK) ORDER BY 1 desc
*/

AS
     BEGIN
         BEGIN TRY
             
              ---SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;

             IF OBJECT_ID('tempdb..#TT') IS NOT NULL
                 BEGIN
                     DROP TABLE #TT;
                 END;

             CREATE TABLE #TT
				 (SNo                   INT IDENTITY(1, 1),
				  SPCandidateID         INT,
				  CandidateMigrateTxnID INT
				 );

             INSERT INTO #TT(SPCandidateID, CandidateMigrateTxnID)
                    SELECT CandidateID, CandidateMigrateTxnID
                    FROM TalentArbor.Dbo.CandidateMigrateTxn WITH (NOLOCK)
                    WHERE IsMoved = 0;

          --SELECT * FROM #TT;


             DECLARE @Min INT= 1, @max INT= 0;
		   DECLARE @CandidateID INT= 0, --1241124,
                     @SPCandidateID INT= 0, --1241124,
                     @FirstName VARCHAR(50)= NULL, --'FirstNameSP',
                     @LastName VARCHAR(50)= NULL, --'LastNameSP',
                     @Email VARCHAR(255)= NULL, --'kapilkumarSP@rangam.com',
                     @Mobile VARCHAR(15)= NULL, --'12121212',
                     @Address1 VARCHAR(200)= NULL, --'Test Migreted Candi Address For SA to SP',
                     @ZIPCode NVARCHAR(5)= NULL, --'50839',
                     @ProfileUrl NVARCHAR(500)= NULL, --'test url',
                     @IsOn BIT= 1, 
				 @Birthdate DATETIME= NULL, 
				 @CandidateMigrateTxnID INT= 0;
				 
             SELECT @max = COUNT(1) FROM #TT;

             WHILE @Min <= @max
                 BEGIN

                     SElECT @CandidateID = 0, --1241124,
                     @SPCandidateID = 0, --1241124,
                     @FirstName = NULL, --'FirstNameSP',
                     @LastName = NULL, --'LastNameSP',
                     @Email = NULL, --'kapilkumarSP@rangam.com',
                     @Mobile = NULL, --'12121212',
                     @Address1 = NULL, --'Test Migreted Candi Address For SA to SP',
                     @ZIPCode = NULL, --'50839',
                     @ProfileUrl = NULL, --'test url',
                     @IsOn = 1, 
				 @Birthdate = NULL, 
				 @CandidateMigrateTxnID = 0;


                     SELECT @SPCandidateID = SPCandidateID,
                            @CandidateMigrateTxnID = CandidateMigrateTxnID
                     FROM #TT WHERE SNo = @min;

				

                     SELECT @FirstName = FirstName,
                            @LastName = LastName,
                            @Email = Email,
                            @Mobile = Mobile,
                            @Address1 = [Address],
                            @ZIPCode = ZipCode,
                            @ProfileUrl = NULL,
                            @IsOn = 1,
                            @Birthdate = NULl
                     FROM TalentArbor.Dbo.vw_CandidateBasicDetail WITH (NOLOCK)
                     WHERE CandidateID = @SPCandidateID;


                     DECLARE @ID INT= 0, @CreatedOrModifiedBy INT= 55, @AddressID INT= 0;

                     --Select  @Email , @Mobile

				 IF EXISTS
                     (
                         SELECT 1
                         FROM SourceAbled.[dbo].[CandidateMaster] WITH (NOLOCK)
                         WHERE Email = @Email
                               OR 
						 (LEN(@Mobile) > 1 and  
						 Mobile = @Mobile )
                     )
                         BEGIN
					    GOTO SkipInsertCand;
                         END;

				    
				    
                     BEGIN TRANSACTION;
                     IF @Email IS NOT NULL
                        AND @Email <> ''
                        AND @CandidateID = 0
                         BEGIN
                         --Print 'Inset into Cand'
					    INSERT INTO SourceAbled.[dbo].[CandidateMaster]
							  (FirstName,
							   LastName,
							   Birthdate,
							   Email,
							   ProfileUpdatedOn,
							   Mobile,
							   CreatedBy,
							   CreatedDate,
							   IsRAR,
							   CompanyID
							  )
                             VALUES
							  (RTRIM(LTRIM(@FirstName)),
							   RTRIM(LTRIM(@LastName)),
							   @Birthdate,
							   RTRIM(LTRIM(LOWER(@Email))),
							   GETDATE(),
							   REPLACE(@Mobile, '-', ''),
							   @CreatedOrModifiedBy,
							   GETDATE(),
							   0,
							   1
							  );

                             SET @CandidateID = IDENT_CURRENT('SourceAbled.dbo.CandidateMaster');

                             DECLARE @ZIPCodeID INT= 0;
                             
					    SELECT TOP 1 @ZIPCodeID = zipcodeid
                             FROM SourceAbled.dbo.zipcodemaster WITH (nolock)
                             WHERE zipcode = RTRIM(LTRIM(@ZIPCode));
                             
					    IF(@CandidateID > 0
                                AND @ZIPCodeID <> 0)
                                 BEGIN
                                     IF(@AddressID = 0
                                        OR NOT EXISTS
                                       (
                                           SELECT 1
                                           FROM SourceAbled.dbo.[AddressMaster] WITH (NOLOCK)
                                           WHERE AddressID = @AddressID
                                       ))
                                         BEGIN
                                             INSERT INTO SourceAbled.[dbo].[AddressMaster]
                                             ([address1],
                                              [address2],
                                              [zipcodeid]
                                             )
                                             VALUES
                                             (RTRIM(LTRIM(@Address1)),
                                              '',
                                              @ZIPCodeID
                                             );
                                             SET @AddressID = IDENT_CURRENT('SourceAbled.dbo.AddressMaster');
                                             INSERT INTO SourceAbled.[dbo].[CandidateContactTxn]
                                             ([AddressID],
                                              [CandidateID]
                                             )
                                             VALUES
                                             (@AddressID,
                                              @CandidateID
                                             );
                                         END;
                                 END;
                             IF @CandidateID > 0
                                 BEGIN
                                     IF NOT EXISTS
                                     (
                                         SELECT 1
                                         FROM SourceAbled.dbo.CandidatePortal WITH (NOLOCK)
                                         WHERE CandidateID = @CandidateID
                                     )
                                         BEGIN
                                             INSERT INTO SourceAbled.[DBO].[CandidatePortal]
                                             (PortalName,
                                              PortalNameID,
                                              CANDIDATEID,
                                              CreatedDate,
                                              CreatedBy,
                                              ProfileUrl
                                             )
                                             VALUES
                                             ('SourcePros ATS',
                                              2,
                                              @CandidateID,
                                              GETDATE(),
                                              @CreatedOrModifiedBy,
                                              @ProfileUrl
                                             );
                                         END;
                                     IF(NOT EXISTS
                                       (
                                           SELECT 1
                                           FROM SourceAbled.[DBO].[CandidateNotificationOnOff] WITH (NOLOCK)
                                           WHERE CandidateId = @CandidateId
                                       ))
                                         BEGIN
                                             INSERT INTO SourceAbled.[DBO].CandidateNotificationOnOff
                                             ([IsOn],
                                              [OnDatetime],
                                              [CandidateID],
                                              [CompanyID]
                                             )
                                             VALUES
                                             (@IsOn,
                                              GETDATE(),
                                              @CandidateId,
                                              1
                                             );
                                         END;
                                 END;
                         END;
                     		 

                             EXEC [SOURCEPROS].[dbo].[Usp_IU_CandidateMigrateTxn]
                                  @CandidateMigrateTxnID = @CandidateMigrateTxnID,
                                  @CandidateID = @SPCandidateID,
                                  @IsMoved = 1,
                                  @SACandidateID = @CandidateID;
						    
                     COMMIT TRANSACTION;

                     SkipInsertCand:

                     SET @min = @min + 1;
                 END;

			  IF @@TRANCOUNT = 0
                         BEGIN
					   SELECT 1;
                         END;
             

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRANSACTION;
                 END;
             SELECT 0;
		   EXEC dbo.Usperrorhandling
         END CATCH;
     END;

GO

