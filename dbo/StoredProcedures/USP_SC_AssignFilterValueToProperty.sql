CREATE PROCEDURE [dbo].[USP_SC_AssignFilterValueToProperty]      
-- =============================================              
-- Author  : Brijesh            
-- Create date : 25 July 2025      
-- Description : Get properties assigned from the filter keyword         
    @FilterValue NVARCHAR(255)      
AS      
BEGIN      
      
BEGIN TRY      
    SET NOCOUNT ON;      
      
      
 set @FilterValue = lower(isnull(@FilterValue,''));      
      
    -- Match with State      
    IF EXISTS (SELECT 1 FROM StateMaster WITH (NOLOCK) WHERE StateName = @FilterValue)      
    BEGIN      
         Select 'State' AS PropertyName, StateName + ' (' + StateShortName + ')' AS PropertyValue, CountryID      
        FROM StateMaster WITH (NOLOCK)      
        WHERE lower(StateName) =  @FilterValue;      
        RETURN;      
    END      
      
    -- Match with City      
    IF EXISTS (SELECT 1 FROM CityMaster WITH (NOLOCK) WHERE CityName = @FilterValue)      
    BEGIN      
        SELECT 'City' AS PropertyName, CityName+', '+ SM.StateShortName AS PropertyValue,SM.CountryID      
        FROM CityMaster  CM WITH (NOLOCK)      
		INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID=CM.StateID      
        WHERE CityName = @FilterValue;      
        RETURN;      
    END      
      
    -- Match with Category      
    IF EXISTS (SELECT 1 FROM CategoryMaster WITH (NOLOCK) WHERE CategoryName = @FilterValue)      
    BEGIN      
        SELECT 'Category' AS PropertyName, CategoryName AS PropertyValue      
        FROM CategoryMaster WITH (NOLOCK)      
        WHERE CategoryName = @FilterValue;      
        RETURN;      
    END      
      
    -- Match with RemoteType      
    IF EXISTS (SELECT 1 FROM RemoteOptionTypeMaster WITH (NOLOCK) WHERE DisplayCaption = @FilterValue)      
    BEGIN      
        SELECT 'RemoteType' AS PropertyName, DisplayCaption  AS PropertyValue      
        FROM RemoteOptionTypeMaster WITH (NOLOCK)      
        WHERE DisplayCaption   = @FilterValue;      
        RETURN;      
    END      
      
    -- Not found      
    SELECT NULL AS PropertyName, NULL AS PropertyValue;      
      
  SET NOCOUNT OFF;      
   END TRY      
 BEGIN CATCH      
  EXEC uspErrorHandling;      
 END CATCH;      
END

GO

