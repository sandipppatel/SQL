
CREATE PROCEDURE [Usp_SC_Get_UserDetailsByUserId]

-- =============================================
-- Author		: Aravindhan
-- Create date	: 02/14/2022
-- Description	: Get all details of user by user ID
-- EXEC command : EXEC [Usp_SC_Get_UserDetailsByUserId] '9169'
-- =============================================	
-- Included SPClientID and UserID on 19-Jul-2022 By Aravindhan
-- =============================================
-- Updated By	: Aravindhan
-- Update On	: 21-Jul-2022, 
-- Reason		: Added SP ClientHiringManager Column from clientUserTxn
-- =============================================
@UserID INT = 0

AS
BEGIN
	BEGIN TRY
	 SET NOCOUNT ON;             
	  declare @ClientID INT = 0,@DisplayUserName Varchar(50)=null;
	  SELECT @ClientID = ClientID from ClientUserTxn WITH(NOLOCK) where UserID = @UserID
	  SELECT @DisplayUserName = DisplayUserName from Usermaster WITH(NOLOCK) where UserID = @UserID
	  DECLARE @tblDisplayName AS TABLE
             (ID       INT IDENTITY(1, 1),
              Name Varchar(50)
             );
	  INSERT INTO @tblDisplayName(Name)
                    SELECT [Data]
                    FROM dbo.split(@DisplayUserName, ' ');
	  IF(@UserID IS NOT NULL)
		BEGIN
				SELECT 
				   UM.UserID AS UserID, 
				  (Select Top 1 Name from @tblDisplayName where ID = 1)  AS FirstName,
				  (Select Top 1 Name from @tblDisplayName where ID = 2)  AS LastName,
				  UM.UserEmail AS UserEmail,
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
				  AD.CityName AS City,
				  AD.StateName AS State,
				  AD.CountryName AS Country,
				  AD.CountryShortName AS CountryShortName,
				  AD.Address1 AS Address,
				  AD.ZIPCode AS ZipCode, 
				  JTM.JobTitleText,
				  CAT.ClientID AS SPClientID, 
				  SpUm.UserID AS SourceProsUserId,
				  SCUT.ClientHiringManagerID AS SPClientHiringManagerID,
				  CommunityRoleID=( SELECT STUFF((SELECT ','+ LTRIM(RTRIM(STR(UCRT.CommunityRoleID)))
					FROM communitymemberroletxn UCRT
						INNER JOIN UserCommunityMappingTxn UCMT
							ON UCMT.CommunityMemberID = UCRT.CommunityMemberID
						WHERE UCMT.Userid = UM.UserID
						FOR XML PATH('')), 1, 1, '')) 
				 
				 	,um.PasswordHashEncoded
					,um.Salt
				  FROM [dbo].[UserMaster] UM WITH (NOLOCK)
				  INNER JOIN ClientMaster Cm WITH(NOLOCK) ON cm.ClientID = @ClientID
				  LEFT JOIN clientaddresstxn CA on CA.ClientID =CM.ClientID
				  LEFT JOIN LocalSettings LS WITH(NOLOCK) ON LS.USERID = UM.USERID
				 -- LEFT JOIN UserPreferenceTxn UPT WITH(NOLOCK) ON UPT.USERID = UM.USERID
				  LEFT JOIN JobTitleMaster JTM WITH(NOLOCK)  ON UM.JobTitleID = JTM.JobTitleID	
				  LEFT JOIN [vw_SC_AddressDetail] AD on CA.AddressID=AD.AddressID					 
				  LEFT JOIN TalentArbor.dbo.Usermaster SpUm WITH(NOLOCK) ON SpUm.UserEmail =  Um.UserEmail
				  LEFT JOIN TalentArbor.dbo.ClientAtsTxn CAT WITH(NOLOCK) ON CAT.MappingClientID = @ClientID
				  LEFT JOIN TalentArbor.dbo.ClientUserTxn SCUT  WITH(NOLOCK) ON SCUT.UserID = SpUm.UserID
				 
				  WHERE UM.UserID = @UserID			  		
				  --SELECT @ClientID = ClientID from ClientUserTxn WITH(NOLOCK) where UserID = @UserID  
				  SELECT TalentChannelID from ClientTalentChannelTxn WITH(NOLOCK) Where ClientID = @ClientID and IsActive = 1		 		  	
				  SELECT KeyText,ValueText from  UserPreferenceTxn UPT WITH(NOLOCK) WHERE UserID = @UserID	--To Be Changes as KeyValuePair (Table 3)  
	 END;		  SELECT KeyText,ValueText from  ClientPreferenceTxn CPT WITH(NOLOCK) WHERE  ClientID = @ClientID 
	 SET NOCOUNT OFF;
	 END TRY
	 BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	 END CATCH;
END;

GO

