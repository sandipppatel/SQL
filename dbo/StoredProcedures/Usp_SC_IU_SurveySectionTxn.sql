
CREATE PROCEDURE [Usp_SC_IU_SurveySectionTxn]
@SurveySectionMasterId INT=0, @SectionName NVARCHAR (256)='', @SurveyMasterId INT=0, @CompanyId INT=0, @IsActive BIT=0, @CreatedByOrModifyBy INT=0, @ImagePath NVARCHAR (MAX)='', @IsPaid BIT=0, @SortOrder INT=0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1
                       FROM   SurveySectionMaster AS SSM WITH (NOLOCK)
                       WHERE  SSM.SurveySectionMasterId = @SurveySectionMasterId)
            BEGIN
                BEGIN TRANSACTION;
                INSERT  INTO [dbo].[SurveySectionMaster] ([SectionName], [SurveyMasterId], [CompanyId], [IsActive], [CreatedBy], [CreatedDate], [ImagePath], [IsPaid], [SortOrder])
                VALUES                                  (@SectionName, @SurveyMasterId, @CompanyId, @IsActive, @CreatedByOrModifyBy, GETDATE(), @ImagePath, @IsPaid, @SortOrder);
                COMMIT TRANSACTION;
                SET @SurveySectionMasterId = IDENT_CURRENT('SurveySectionMaster');
            END
        ELSE
            BEGIN
                UPDATE [dbo].[SurveySectionMaster]
                SET    [SectionName]    = RTRIM(LTRIM(@SectionName)),
                       [SurveyMasterId] = @SurveyMasterId,
                       [IsActive]       = @IsActive,
                       [ModifyBy]       = @CreatedByOrModifyBy,
                       [ModifyDate]     = GETDATE(),
                       [ImagePath]      = @ImagePath,
                       [IsPaid]         = @IsPaid,
                       [SortOrder]      = @SortOrder
                WHERE  SurveySectionMasterId = @SurveySectionMasterId;
            END
        SELECT @SurveySectionMasterId;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        EXECUTE uspErrorHandling ;
    END CATCH
    SET NOCOUNT OFF;
END

GO

