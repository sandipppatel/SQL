CREATE PROCEDURE [dbo].[Usp_RTN_SendMailForForgetPassword]
-- =============================================
-- Author		: SANDIP PATEL
-- Create date	: 12-12-2017
-- Description	: Email send to candidate's passed emailid, It is used for getting email verification and reset password.
-- Parameters	: Exec [Usp_RTN_SendMailForForgetPassword]  'sandippatel@rangam.com' 
-- =============================================
-- Add the parameters for the stored procedure here		
@EmailTo VARCHAR(250) = NULL
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;
		   DECLARE @EmailTemplateID int  = 65
		   DECLARE @CreatedBy INT =  (SELECT TOP 1 UserID
								FROM USerMaster
								WHERE DisplayUserName = 'RTN')
             IF EXISTS
             (
                 SELECT 1
                 FROM CandidateMaster WITH (NOLOCK)
                 WHERE Email = @EmailTo
             )
                 BEGIN
				
                     DECLARE @EmailToCandidateID INT= 0, 
						  @CandidateID INT= 0, 
						  @RandEmailCode INT = 0,
						  @EmailBody VARCHAR(MAX)= '',
						  @CandidateName VARCHAR(100) = '';

				 ReGenerateCode:

				 SET @RandEmailCode = CAST((RAND() * (899999) + 100000) as int) --CAST(RAND()*1000000 as INT)

				 IF LEN(@RandEmailCode) = 3
				    BEGIN
					   SET @RandEmailCode = '170' + @RandEmailCode
				    END 
				 ELSE IF LEN(@RandEmailCode) = 4
				    BEGIN
					   SET @RandEmailCode = '10' + @RandEmailCode
				    END 
				 ELSE IF LEN(@RandEmailCode) = 5
				    BEGIN
					   SET @RandEmailCode = '0' + @RandEmailCode
				    END 
				 ELSE IF LEN(@RandEmailCode) <3
				    BEGIN
					   GOTO ReGenerateCode
				    END
				      

				 SELECT top 1 @CandidateID = CandidateID, @CandidateName = ISNULL([CandidateName],'')
						  FROM [dbo].[vw_CandidateBasicDetail] WITH (NOLOCK)
							 WHERE Email = @EmailTo
                   
                     BEGIN TRAN;

                     SELECT @EmailBody = TemplateFile
                     FROM TemplateMaster
                     WHERE TemplateID = @EmailTemplateID;
                     SET @EmailBody = REPLACE(REPLACE(REPLACE(REPLACE(@EmailBody, '#JobseekerEmail#', @EmailTo), '#EmailCode#', RTRIM(LTRIM(STR(@RandEmailCode)))), '#JobseekerName#',@CandidateName),'#RangamURL#', '#');

				 
				INSERT INTO dbo.CandidateAppVerification 
				    (
				    EmailCode,
				    CandidateId,
				    IsVerify
				    )
				    VALUES
				    (
				    @RandEmailCode, 
				    @CandidateID,
				    0
				    )


                     INSERT INTO [dbo].[EmailToCandidate]
                     ([FromEmailID],
                      [EmailTo],
                      [EmailSubject],
                      [EmailBody],
                      [EmailSentDate],
                      [EmailSentTypeID],
                      [RequirementID],
                      [UserID]
                     )
                     VALUES
                     (
                     --(
                     --    SELECT TOP 1 FromEmailID
                     --    FROM FromEmailMaster
                     --    WHERE UserID = 55
                     --),
				 1,
                     @EmailTo,
                     (SELECT TOP 1 TemplateTitle from TemplateMaster Where TemplateID = @EmailTemplateID ) ,
                     @EmailBody,
                     GETDATE(),
                     2,
                     NULL,
                     @CreatedBy
                     );
                     SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');
                     IF @EmailToCandidateID > 0
                        AND EXISTS
                     (
                         SELECT 1
                         FROM CandidateMaster WITH (NOLOCK)
                         WHERE Email = @EmailTo
                     )
                         BEGIN
                             INSERT INTO [dbo].[EmailToCandidateTxn]
                             (EmailToCandidateID,
                              CandidateID
                             )
                             VALUES
                             (@EmailToCandidateID,
						  @CandidateID
                             );
                             EXEC usp_IU_Replica_EmailToCandidate
                                  @EmailToCandidateID;
                         END;
                     COMMIT TRAN;
                     IF @@TRANCOUNT = 0
                         BEGIN
                             SELECT *, @CandidateID AS CandidateID
                             FROM dbo.UDF_GetSPStatusAndMessage(1, 239);
                         END;
                 END
			  ELSE 
			  BEGIN
				 SELECT *
				 FROM dbo.UDF_GetSPStatusAndMessage(0, 206);
			  END;

         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(0, 15);
                 END;
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

