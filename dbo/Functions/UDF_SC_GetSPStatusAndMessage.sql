CREATE FUNCTION [dbo].[UDF_SC_GetSPStatusAndMessage]
-- =============================================
-- Author:		SUNIL PATEL
-- Create date:	06-12-2021
-- Description:	<PASS MESSAGE FOR SP EXECUTION RESULT. LIKE IT IS EXECUTED SUCCESSFULLY OR NOT.>
-- EXEC command	: Exec [UDF_SC_GetSPStatusAndMessage] 1,1
-- =============================================
(	
	 @Status int,
	 @MessageID int 
)
RETURNS TABLE 
AS
RETURN 
(
	SELECT @Status as [Code], MessageText as Message FROM MessageMaster WHERE MessageID = @MessageID
)

GO

