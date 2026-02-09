CREATE PROCEDURE [Beta_Usp_Career_Get_SenderMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 4th June 2020
-- Description	: Get Record of dbo.SenderMaster
--Parameters	: Exec [Beta_Usp_Career_Get_SenderMaster] 
-- =============================================
@SenderID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT SenderID,
                    SMTPID,
                    SenderName,
                    SenderEmail,
                    Password,
                    IsConfirmed,
                    IsActive
             FROM SenderMaster WITH (NOLOCK)
             WHERE SenderID = @SenderID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

