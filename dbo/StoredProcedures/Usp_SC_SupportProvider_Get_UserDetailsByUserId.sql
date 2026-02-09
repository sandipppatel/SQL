
CREATE PROCEDURE[Usp_SC_SupportProvider_Get_UserDetailsByUserId]  
  
-- =============================================        
-- Author  : Shilpa Kulkarni       
-- Create date : 15-May-2024        
-- Description : Support Provider User Details By UserId  
-- EXEC Usp_SC_SupportProvider_Get_UserDetailsByUserId 90142  
-- =============================================        
@UserID INT = 0      
AS      
BEGIN      
    BEGIN TRY      
        SET NOCOUNT ON;                   
            
        DECLARE @SupportProviderID INT = 0,    
                @DisplayUserName Varchar(50) = null;      
        
        SELECT @SupportProviderID = SupportProviderID FROM SupportProviderUserTxn WITH (NOLOCK) WHERE UserID = @UserID;      
        SELECT @DisplayUserName = DisplayUserName FROM Usermaster WITH (NOLOCK) WHERE UserID = @UserID;      
    
        DECLARE @tblDisplayName AS TABLE      
        (      
            ID INT IDENTITY(1, 1),      
            Name Varchar(50)      
        );      
    
        INSERT INTO @tblDisplayName(Name)      
        SELECT [Data]      
        FROM dbo.split(@DisplayUserName, ' ');      
    
        IF (@UserID IS NOT NULL)      
        BEGIN      
            SELECT       
                UM.UserID AS UserID,       
                ISNULL((SELECT TOP 1 Name FROM @tblDisplayName WHERE ID = 1), '') AS FirstName,      
                ISNULL((SELECT TOP 1 Name FROM @tblDisplayName WHERE ID = 2), '') AS LastName,      
                UM.UserEmail AS UserEmail,      
                UM.DisplayUserName AS DisplayUserName,      
                UM.Password AS Password,      
                 spc.OfficeNumber  AS PhoneNumber,      
                UM.RoleID,      
                LS.TimeZone,      
                LS.DateFormat,      
                LS.TimeFormat,      
                LS.WeekDay,      
                LS.Calender,      
                LS.Language,      
                spm.SupportProviderName AS CompanyName,      
                AD.CityName AS City,      
                AD.StateName AS State,      
                AD.CountryName AS Country,      
                AD.CountryShortName AS CountryShortName,      
                AD.Address1 AS Address,      
                AD.ZIPCode AS ZipCode,       
                JTM.JobTitleText,      
                UPC.IsEmail,      
                UPC.IsPhone,      
                UPC.IsSMS,      
                UM.PasswordHashEncoded,      
                UM.Salt      
            FROM SupportProviderUserTxn spu INNER JOIN     
            [dbo].[UserMaster] UM WITH (NOLOCK) ON spu.UserID = UM.UserID    
            LEFT JOIN SupportProviderMaster spm WITH (NOLOCK) ON spm.SupportProviderID = spu.SupportProviderID           
            LEFT JOIN LocalSettings LS WITH (NOLOCK) ON LS.USERID = UM.USERID         
            LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON UM.JobTitleID = JTM.JobTitleID       
            LEFT JOIN SupportProviderAddressTxn spAt WITH (NOLOCK) ON spAt.SupportProviderID = spm.SupportProviderID  
            LEFT JOIN UserPreferredCommunication UPC WITH (NOLOCK) ON UPC.UserID = UM.USERID      
            LEFT JOIN [vw_SC_AddressDetail] AD ON AD.AddressID = spAt.AddressID     
			LEFT JOIN SupportProviderContactTxn spc ON spc.SupportProviderID = spm.SupportProviderID  AND spc.UserID = UM.UserID
            WHERE UM.UserID = @UserID;      
    
            SELECT KeyText, ValueText FROM UserPreferenceTxn UPT WITH (NOLOCK) WHERE UserID = @UserID; -- To Be Changes as KeyValuePair (Table 3)        
        END;        
    
        SET NOCOUNT OFF;      
    END TRY      
    BEGIN CATCH      
        EXEC dbo.uspErrorHandling;      
    END CATCH;      
END;

GO

