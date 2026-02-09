
CREATE PROCEDURE [Usp_SC_Get_AdminUserDetailsByClientId]

-- =============================================
-- Author		: Aravindhan
-- Create date	: 03/25/2022
-- Description	: Get all details of admin user by Client ID
-- EXEC command : EXEC [Usp_SC_Get_AdminUserDetailsByClientId] '3525'
-- =============================================	
@ClientID INT = 0

AS
BEGIN
	BEGIN TRY
	 SET NOCOUNT ON;             
	  DECLARE @UserID INT = 0;
		  SELECT @UserID = UM.UserID FROM usermaster UM  WITH(NOLOCK)		  
		  INNER JOIN ClientUserTxn cut WITH(NOLOCK) ON cut.UserID = UM.UserID 
		  --INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = CUT.ClientID 	
		  WHERE   UM.RoleID = 9 AND CUT.ClientID =  @ClientID 	 	  	
	  IF(@UserID IS NOT NULL)
		BEGIN
				SELECT 
				  UM.UserID AS UserID, 
				  UM.UserEmail AS UserEmail,
				  (substring(DisplayUserName,1,CHARINDEX(' ',DisplayUserName)-1)) AS FirstName,
				  substring(DisplayUserName, CHARINDEX(' ',DisplayUserName),len(DisplayUserName)-CHARINDEX(' ',DisplayUserName)+1) AS LastName,				
				  UM.DisplayUserName AS DisplayUserName,
				  UM.Password AS Password,
				  UM.WorkPhone As PhoneNumber,
				  UM.RoleID,
				  LS.TimeZone,
				  LS.DateFormat,
				  LS.TimeFormat,
				  LS.WeekDay,
				  LS.Calender,
				  LS.Language,
				  cm.ClientName AS CompanyName,
				  cm.ClientID AS ClientID,
				  AD.CityName AS City,
				  AD.StateName AS State,
				  AD.CountryName AS Country,
				  AD.CountryShortName AS CountryShortName,
				  AD.Address1 AS Address,
				  AD.ZIPCode AS ZipCode, 
				  JTM.JobTitleText						
				  FROM [dbo].[UserMaster] UM WITH (NOLOCK)
				  INNER JOIN ClientMaster Cm WITH(NOLOCK) ON cm.ClientID = @ClientID
				  LEFT JOIN clientaddresstxn CA on CA.ClientID =CM.ClientID
				  LEFT JOIN LocalSettings LS WITH(NOLOCK) ON LS.USERID = UM.USERID				
				  LEFT JOIN JobTitleMaster JTM WITH(NOLOCK)  ON UM.JobTitleID = JTM.JobTitleID	
				  LEFT JOIN [vw_SC_AddressDetail] AD on CA.AddressID=AD.AddressID	 
				  WHERE UM.UserID = @UserID			  						   
				  SELECT TalentChannelID from ClientTalentChannelTxn WITH(NOLOCK) Where ClientID = @ClientID and IsActive = 1		 		  	
				  SELECT KeyText,ValueText from  UserPreferenceTxn UPT WITH(NOLOCK) WHERE UserID = @UserID	--To Be Changes as KeyValuePair (Table 3)  
	 END;		
	 SET NOCOUNT OFF;
	 END TRY
	 BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	 END CATCH;
END;

GO

