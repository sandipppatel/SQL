CREATE PROCEDURE [usp_Get_ClientPartner] 
/*
=====================================================
Author		:	Sandip Patel
Created ON.	:	14/07/2016
Description :	Fetch Seingle Records from ClientPartner Table.
Parameter	:	

EXEC [USP_GET_CLIENTPARTNER] @CLIENTPARTNERID = 1
======================================================
*/
 @ClientPartnerID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	IF(@ClientPartnerID<>0)
		BEGIN
			
		 

			SELECT  ClientPartnerID
					,CM.ClientName
					,FirstName
					,LastName
					,csm.Email
					,PhoneNumber
					,csm.IsActive
					,csm.IsVMSIncluded
					,csm.ServiceFee
					,csm.ServiceFeeType
					,csm.IsHiringMgrIncluded
					,csm.OrganizationName
	   FROM dbo.ClientPartner csm WITH(NOLOCK)
	   INNER JOIN ClientMaster cm WITH(NOLOCK) ON cm.ClientID=csm.ClientID
			WHERE ClientPartnerID = @ClientPartnerID
			OPTION (RECOMPILE);

		END				
	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

