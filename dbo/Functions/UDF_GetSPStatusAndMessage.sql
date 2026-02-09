-- =============================================
-- Author:		SANDIP PATEL
-- Create date:	12/12/2017
-- Description:	<PASS MESSAGE FOR SP EXECUTION RESULT. LIKE IT IS EXECUTED SUCCESSFULLY OR NOT.>
-- =============================================
CREATE FUNCTION [dbo].[UDF_GetSPStatusAndMessage]
(	
	 @Status bit,
	 @MessageID int 
)
RETURNS TABLE 
AS
RETURN 
(
	SELECT @Status as [Status], MessageText as Message FROM MessageMaster WHERE MessageID = @MessageID
)

GO

