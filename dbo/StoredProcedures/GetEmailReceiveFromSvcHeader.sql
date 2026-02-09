
CREATE PROCEDURE [dbo].[GetEmailReceiveFromSvcHeader]
	
AS
BEGIN

select * from EmailReceiveFromSvcHeader 
where IsNull(Synced,0) = 0

END

GO

