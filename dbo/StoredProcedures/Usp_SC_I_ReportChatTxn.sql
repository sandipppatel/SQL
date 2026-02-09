
CREATE PROCEDURE[Usp_SC_I_ReportChatTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 02-03-2023
-- Description:	Report Chat Txn
-- =============================================
@ReasonText as varchar(500) 
,@CommunityChatID as int 
,@ReasonActionID as int 
,@CreatedBy as int         
,@ReportCommunityMemberID as int 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY

	DECLARE @ID AS INT = 0;

		INSERT INTO [dbo].[ReportChatTxn]
           ([ReasonText]
           ,[CommunityChatID]
           ,[ReasonActionID]
           ,[CreatedBy]
           ,[CreatedDate]
           ,[ChatActionID]           
           ,[ReportCommunityMemberID])
     VALUES
           (@ReasonText
           ,@CommunityChatID
           ,@ReasonActionID
           ,@CreatedBy
           ,GETDATE()
           ,1
           ,@ReportCommunityMemberID);

		SET @ID = IDENT_CURRENT('ReportChatTxn');

		SELECT @ID;
	END TRY
	BEGIN CATCH
	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

