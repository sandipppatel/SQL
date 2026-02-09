
CREATE PROCEDURE [Usp_SC_IU_TrainingSurveyTypeTrnx]
@SurveyTypeMasterId INT=0, @Name NVARCHAR (1024)='', @Description NVARCHAR (4000)='', @TenantMasterId INT=0, @IsActive BIT=0, @CreatedOrModifiedBy INT=0, @CompanyId INT=0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1
                       FROM   SurveyTypeMaster AS STM WITH (NOLOCK)
                       WHERE  STM.SurveyTypeMasterId = @SurveyTypeMasterId)
            BEGIN
                BEGIN TRANSACTION;
                INSERT  INTO [dbo].[SurveyTypeMaster] ([TenantMasterId], [CompanyId], [SurveyTypeName], [IsActive], [CreatedBy], [CreatedDate])
                VALUES                               (@TenantMasterId, @CompanyId, @Name, @IsActive, @CreatedOrModifiedBy, GETDATE());
                COMMIT TRANSACTION;
                SET @SurveyTypeMasterId = IDENT_CURRENT('SurveyTypeMaster');
            END
        ELSE
            BEGIN
                UPDATE [dbo].[SurveyTypeMaster]
                SET    [TenantMasterId] = @TenantMasterId,
                       [CompanyId]      = @CompanyId,
                       [SurveyTypeName] = @Name,
                       [IsActive]       = @IsActive,
                       [ModifyBy]       = @CreatedOrModifiedBy,
                       [ModifyDate]     = GETDATE()
                WHERE  SurveyTypeMasterId = @SurveyTypeMasterId;
            END
        SELECT @SurveyTypeMasterId;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        EXECUTE uspErrorHandling ;
    END CATCH
    SET NOCOUNT OFF;
END

GO

