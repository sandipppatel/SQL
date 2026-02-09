
CREATE PROCEDURE [Usp_SC_IU_TrainingSurveyTxn]
@SurveyMasterId INT=0, @Name NVARCHAR (1024)='', @Description NVARCHAR (4000)='', @SurveyTypeMasterId INT=0, @IsActive BIT=0, @CreatedOrModifiedBy INT=0, @CompanyId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1
                       FROM   SurveyMaster AS SM WITH (NOLOCK)
                       WHERE  SM.SurveyMasterId = @SurveyMasterId)
            BEGIN
                BEGIN TRANSACTION;
                INSERT  INTO [dbo].[SurveyMaster] ([Name], [Description], [SurveyTypeMasterId], [IsActive], [CreatedBy], [CreatedDate], [CompanyId])
                VALUES                           (@Name, @Description, @SurveyTypeMasterId, @IsActive, @CreatedOrModifiedBy, GETDATE(), @CompanyId);
                COMMIT TRANSACTION;
                SET @SurveyMasterId = IDENT_CURRENT('SurveyMaster');
            END
        ELSE
            BEGIN
                UPDATE [dbo].[SurveyMaster]
                SET    [Name]               = RTRIM(LTRIM(@Name)),
                       [Description]        = RTRIM(LTRIM(@Description)),
                       [SurveyTypeMasterId] = @SurveyTypeMasterId,
                       [IsActive]           = @IsActive,
                       ModifydBy            = @CreatedOrModifiedBy,
                       ModifyDate           = GETDATE(),
                       CompanyId            = @CompanyId
                WHERE  SurveyMasterId = @SurveyMasterId;
            END
        SELECT @SurveyMasterId;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        EXECUTE uspErrorHandling ;
    END CATCH
    SET NOCOUNT OFF;
END

GO

