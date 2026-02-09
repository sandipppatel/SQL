CREATE PROCEDURE [Beta_Usp_Career_GetAll_SMTPMasterFordrp]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 5th June 2020
-- Description	: Get All Record of dbo.SMTPMaster
--Parameters	: Exec [Beta_Usp_Career_GetAll_SMTPMasterFordrp]
-- =============================================
@SMTPID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @IsIncludeActiveOnly BIT= 1;
             IF(@SMTPID > 0)
                 BEGIN
                     SELECT @IsIncludeActiveOnly = IsActive
                     FROM SMTPMaster WITH (NOLOCK)
                     WHERE SMTPID = @SMTPID;
                 END;
             SELECT SMTPID,
                    ServerName,
                    IsActive
             FROM SMTPMaster WITH (NOLOCK)
             WHERE((@IsIncludeActiveOnly = 1
                    AND IsActive = 1)
                   OR (@IsIncludeActiveOnly = 0
                       AND 1 = 1))
             ORDER BY ServerName ASC;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

