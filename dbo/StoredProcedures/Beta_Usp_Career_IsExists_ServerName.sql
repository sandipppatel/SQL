CREATE PROCEDURE [Beta_Usp_Career_IsExists_ServerName]

/*
Author		:	Drashti Patel
Created ON.	:	4th June 2020
Description :	check whether Server Name exist at SMTPMaster
Parameter	:	EXEC[Beta_Usp_Career_IsExists_ServerName] 1,'Test tempate1'
*/

@SMTPID     INT          = 0,
@ServerName VARCHAR(50) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@ServerName <> ''
                AND @ServerName IS NOT NULL)
                 BEGIN
                     SELECT ISNULL(
                                  (
                                      SELECT SMTPID
                                      FROM SMTPMaster WITH (NOLOCK)
                                      WHERE ServerName = @ServerName
                                            AND ((@SMTPID <> 0
                                                  AND SMTPID <> @SMTPID)
                                                 OR (@SMTPID = 0
                                                     AND 1 = 1))
                                  ), 0);
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

