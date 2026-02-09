
  
CREATE PROCEDURE [dbo].[Usp_IU_ClientHiringManager_BulkUpload]  
/*  
Author  : Brijesh  
Created On : 12-March-2024  
Description : Inserting hiring managers in bulk  
  
Srno.       UpdatedBy      UpdateOn     Comments  
1.   Brijesh       02-May-2024     Remove like from email where conditions  
2.   Brijesh       23-May-2024     Revised training insertion   
*/  
  
    @ClientID INT = 0,  
    @TrainingConductedBy VARCHAR(150) = NULL,  
    @DTHMBulkUpload DTClientHiringManagerBulkUpload READONLY,  
    @UserID INT = 0,  
 @CompanyID INT = 1  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
  
        IF (@ClientID IS NULL OR @ClientID = 0)  
            RETURN;  
  
        DECLARE @MasterInserted BIT = 0;  
        DECLARE @TrainingInserted BIT = 0;  
  
        -- Loop through the table type  
        DECLARE @TotalRows INT = (SELECT COUNT(*) FROM @DTHMBulkUpload);  
        DECLARE @Index INT = 1;  
  
        WHILE @Index <= @TotalRows  
        BEGIN  
            -- Fetch values from table type  
            DECLARE @Name NVARCHAR(100) = NULL,  
                    @Email NVARCHAR(250) = NULL,  
                    @Division NVARCHAR(100) = NULL,  
                    @Site NVARCHAR(250) = NULL,  
                    @Training NVARCHAR(150) = NULL,  
                    @TrainingDate DATETIME,  
                    @HmDetails VARCHAR(500) = NULL;  
  
            SELECT @Name = FirstName + ' ' + LastName,  
                   @Email = Email,  
                   @Division = Division,  
                   @Site = [Site],  
                   @Training = Training,  
                   @TrainingDate = dbo.UDF_ConvertToDate(TrainingDate)  
            FROM (  
                     SELECT FirstName,  
                            LastName,  
                            Email,  
                            Division,  
                            Site,  
                            Training,  
                            TrainingDate,  
                            ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNum  
                     FROM @DTHMBulkUpload  
                 ) AS Subquery  
            WHERE RowNum = @Index;  
  
            -- Check if information is not blank  
            IF (LEN(@Name + ISNULL(@Email,'')) < 2)  
            BEGIN  
                -- Log invalid data  
                SET @TrainingInserted = 0;  
                SET @Index = @Index + 1;  
                CONTINUE;  
            END  
  
            DECLARE @LogDesc NVARCHAR(250) = '', @Comments VARCHAR(400) = '';  
            SELECT @HmDetails = @Name + '-' + @Email;  
  
            -- Fetch HiringManagerId  
            DECLARE @HiringManagerId INT = 0;  
            SELECT TOP 1 @HiringManagerId = clienthiringmanagerid  
            FROM ClientHiringManagerMaster WITH (NOLOCK)  
            WHERE Trim(email) = Trim(@Email);  
  
            -- Fetch DepartmentId  
            DECLARE @DepartmentID INT = NULL;  
            IF (@Division != '')  
            BEGIN  
                SELECT TOP 1 @DepartmentID = DepartmentID  
                FROM DepartmentMaster WITH (NOLOCK)  
                WHERE DepartmentName LIKE '%' + @Division + '%';  
  
                IF (@DepartmentID IS NULL OR @DepartmentID = 0)  
                BEGIN  
                    SELECT @LogDesc = 'Sr. ' + CAST(@Index AS NVARCHAR(20)) + ' - ' + @Division + ' Department Not Found, Please update department in Ats';  
                    -- Insert logs for department not found  
                    EXEC dbo.usp_IU_WinAppUtility_Logs  
                        @ClientID,  
                        'Hiring managers',  
                        @MasterInserted,  
                        @TrainingInserted,  
                        @HmDetails,  
                        @LogDesc,  
                        @UserID;  
                END  
            END  
            ELSE  
            BEGIN  
                SELECT @LogDesc = 'Sr. ' + CAST(@Index AS NVARCHAR(20)) + ' - No Department Found, Please update department in Ats';  
                -- Insert logs for no department found  
                EXEC dbo.usp_IU_WinAppUtility_Logs  
                    @ClientID,  
                    'Hiring managers',  
                    @MasterInserted,  
                    @TrainingInserted,  
                    @HmDetails,  
                    @LogDesc,  
                    @UserID;  
            END  
  
            -- Get zipcode and zipcodeID  
            DECLARE @Zipcode NVARCHAR(255) = NULL;  
            DECLARE @ZipcodeID INT = NULL;  
            IF (@Site != '' AND @Site IS NOT NULL)  
            BEGIN  
                SELECT TOP 1  
                    @Zipcode = ZIPCode,  
                    @ZipcodeID = ZIPCodeID  
                FROM vw_AddressDetail WITH(NOLOCK)  
                WHERE CityName + ', ' + StateShortName LIKE '%' + @Site + '%';  
            END  
  
            -- Assign default values if not found  
            SET @Zipcode = ISNULL(@Zipcode, '12345');  
            SET @ZipcodeID = ISNULL(@ZipcodeID, 6902);  
  
            -- Check if HiringManagerId is greater than 0  
            IF (@HiringManagerId > 0)  
            BEGIN  
                SET @MasterInserted = 1;  
                SET @Comments += '1.HM(Already Exists) - ' + CAST(@HiringManagerId AS NVARCHAR(20));  
            END  
            ELSE  
            BEGIN  
  
                EXEC dbo.Beta_usp_IU_ClientHiringManagerMaster  
     @ClientHiringManagerID = @HiringManagerId, -- Use OUTPUT to get the updated value  
                    @ClientHiringManagerName = @Name,  
                    @ClientID = @ClientID,  
                    @DepartmentId = @DepartmentId, -- Replace with your actual DepartmentId variable  
     @Title = '-',  
     @Email = @Email,  
     @CreatedOrModifiedBy = 55,  
     @Location = @Site,  
                    @Zipcode = @Zipcode,  
                    @ZIPCodeID = @ZipcodeID, 
					@IsActive = 1,
     @CompanyID = @CompanyID;  
  
                -- Fetch HiringManagerId after insertion  
                SELECT TOP 1 @HiringManagerId = clienthiringmanagerid  
                FROM ClientHiringManagerMaster WITH (NOLOCK) WHERE trim(email) = trim(@Email);  
  
                -- Check if HiringManagerId is still not greater than 0  
                IF (@HiringManagerId <= 0)  
                BEGIN  
                    SET @MasterInserted = 0;  
                    SET @Index = @Index + 1;  
                    SET @Comments += ', 1.HM - Failed to insert/update';  
                    EXEC dbo.usp_IU_WinAppUtility_Logs  
                        @ClientID,  
                        'Hiring managers',  
                        @MasterInserted,  
                        @TrainingInserted,  
                        @HmDetails,  
                        @Comments,  
                        @UserID;  
                    CONTINUE;  
                END  
  
                SET @MasterInserted = 1;  
                SET @Comments += ', 1.HM - ' + CAST(@HiringManagerId AS NVARCHAR(20));  
            END  
  
            IF (@Training IS NOT NULL AND @Training <> '')  
            BEGIN  
                -- Normalize training name  
                SET @Training = CASE  
                                   WHEN @Training LIKE '%I & U%' OR @Training LIKE '%I&U%' OR @Training LIKE '%I AND U%' OR @Training LIKE '%DISABILITY INSIGHTS AND UNDERSTANDINGS%'  
                                       THEN 'I & U'  
                                   WHEN lower(@Training) LIKE lower('%interview%')  
                                       THEN 'Interview'  
                                   ELSE @Training  
                               END;  
  
                -- Fetch TrainingId  
                DECLARE @TrainingId INT = 0, @HmTrainingTxnId INT = 0;  
                SELECT TOP 1 @TrainingId = TrainingTypeMasterID  
                FROM TrainingTypeMaster WITH (NOLOCK)  
                WHERE TrainingType LIKE '%' + @Training + '%';  
  
                IF (@TrainingId IS NULL OR @TrainingId = 0)  
                BEGIN  
                    SET @TrainingInserted = 0;  
         SET @Comments += ', 2.Training - ' + @Training + ' (Not exist in system)';  
                    SET @Index = @Index + 1;  
                    EXEC dbo.usp_IU_WinAppUtility_Logs  
                        @ClientID,  
                        'Hiring managers',  
                        @MasterInserted,  
                        @TrainingInserted,  
                        @HmDetails,  
                        @Comments,  
                        @UserID;  
                    CONTINUE;  
                END  
  
                -- Fetch HiringManagerTrainingTxnId  
                SELECT TOP 1 @HmTrainingTxnId = HiringManagerTrainingTxnID  
                FROM HiringManagerTrainingTxn WITH (NOLOCK)  
                WHERE ClientHiringManagerID = @HiringManagerId AND TrainingTypeMasterID = @TrainingId AND HasCompleted = 1;  
  
                -- Check if the training is already completed  
                IF (@HmTrainingTxnId IS NOT NULL AND @HmTrainingTxnId > 0)  
                BEGIN  
                    SET @TrainingInserted = 0;  
                    SET @Comments += ', 2.Training - ' + @Training + ' (Already Completed)';  
                    SET @Index = @Index + 1;  
                    EXEC dbo.usp_IU_WinAppUtility_Logs  
                        @ClientID,  
                        'Hiring managers',  
                        @MasterInserted,  
                        @TrainingInserted,  
                        @HmDetails,  
                        @Comments,  
                        @UserID;  
                    CONTINUE;  
                END  
  
                EXEC Usp_IU_HiringManagerTrainingData  
                    @HiringManagerTrainingTxnID = @HmTrainingTxnId,  
                    @ClientHiringManagerID = @HiringManagerId,  
                    @TrainingTypeMasterID = @TrainingId,  
                    @ConductedDate = @TrainingDate,  
                    @CompletedDate = @TrainingDate,  
                    @TrainingConductedBy = @TrainingConductedBy,  
                    @Comments = '-',  
                    @CreatedOrModifiedBy = 55;  
  
                IF EXISTS (SELECT 1 FROM HiringManagerTrainingTxn WITH (NOLOCK)  
                           WHERE ClientHiringManagerID = @HiringManagerId AND TrainingTypeMasterID = @TrainingId AND HasCompleted = 1)  
                BEGIN  
                    SET @TrainingInserted = 0;  
                    SET @Comments += ', 2.Training - ' + @Training;  
                END  
  
            END  
  
            SET @Index = @Index + 1;  
            -- Insert logs using your existing stored procedure  
            EXEC dbo.usp_IU_WinAppUtility_Logs  
                @ClientID,  
                'Hiring managers',  
                @MasterInserted,  
                @TrainingInserted,  
                @HmDetails,  
                @Comments,  
                @UserID;  
        END  
  
        -- Your remaining logic goes here...  
  
        SELECT @ClientID;  
    END TRY  
    BEGIN CATCH  
        EXEC dbo.Usperrorhandling;  
    END CATCH;  
END;

GO

