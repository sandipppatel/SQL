CREATE PROCEDURE [Usp_RTN_IU_CandidateResetForgotPassword]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-02-2018
-- Description	: Update Candidate master password
-- Parameters	: EXEC [Usp_RTN_IU_CandidateResetForgotPassword]   
-- Revised - Toseef Khilji - 14/03/2023 - Added input parameter @PasswordhashEncoded and @Salt and related code --toseef   
-- =============================================	
@CandidateID INT           = 0,
@NewPwd      NVARCHAR(100) = NULL,
@PasswordHashEncoded NVARCHAR(2048)=NULL,
@Salt NVARCHAR(2048)=NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@PasswordHashEncoded IS NULL
                OR @PasswordHashEncoded = '')
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(0, 108); --SELECT 108 AS MessageID 
                     RETURN;
                 END;
             IF(@CandidateID <> 0
                AND @CandidateID IS NOT NULL
                AND @PasswordHashEncoded IS NOT NULL)
                 BEGIN
                     --SET @NewPwd = DBO.udf_EncryDecry(@NewPwd, 1);
					 SET @NewPwd = @NewPwd
                     IF EXISTS
                     (
                         SELECT 1
                         FROM [dbo].[CandidateMaster]
                         WHERE CandidateID = @CandidateID
                     )
                         BEGIN
                             UPDATE [dbo].[CandidateMaster]
                               SET
                                   PASSWORD = @NewPwd,
                                   PasswordHashEncoded = @PasswordHashEncoded,
								Salt=CONVERT(varbinary(32), CONVERT(nvarchar(max),@Salt))
                             WHERE CandidateID = @CandidateID;
                             SELECT *
                             FROM dbo.UDF_GetSPStatusAndMessage(1, 18); -- SELECT 18 AS MessageID 
                             RETURN;
                         END;
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             SELECT *
             FROM dbo.UDF_GetSPStatusAndMessage(0, 15); -- SELECT 203 AS MessageID
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

