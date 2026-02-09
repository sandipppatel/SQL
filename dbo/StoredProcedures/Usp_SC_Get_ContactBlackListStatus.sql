
CREATE PROCEDURE [Usp_SC_Get_ContactBlackListStatus]
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==============================================================================
-- Author:		Suchit Khunt
-- Create date:	15042021
--  RUN	  :		exec [Usp_SC_Get_ContactBlackListStatus] @IPAddress='192.168.1.1',@EmailAddress='EMAIL1@BLaCkLIST.COM'
-- Description:	Registration - check for email or IP address blacklisted
-- Revised: Nevish 04-07-2022, Add IsDelete field related changes
-- ==============================================================================
@IPAddress varchar(300) ='',
@EmailAddress varchar (500) = ''
AS
    BEGIN
	   BEGIN TRY
		  SET NOCOUNT ON;
				SELECT top 1 IpBlacklistID FROM IPBlackListMaster WITH (NOLOCK)
							  WHERE 
								(
								    IPAddress = @IPAddress and (@IPAddress <> null or @IPAddress <>'')
								) 
								or 
								( 
								    EmailAddress = @EmailAddress and (@EmailAddress <> null or @EmailAddress <>'')
								) AND ISNULL(IsDelete,0) = 0;

	   END TRY
	   
	   BEGIN CATCH
             EXEC dbo.uspErrorHandling;
        END CATCH;
    END;

GO

