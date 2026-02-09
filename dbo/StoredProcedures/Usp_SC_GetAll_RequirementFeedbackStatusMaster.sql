
CREATE PROCEDURE[Usp_SC_GetAll_RequirementFeedbackStatusMaster]
-- =============================================
/* 
Author		: Hrishikesh Nangare
Create date	: 23 Oct 2024
Description	: To get all data of RequirementFeedbackStatusMaster 
Parameter	: EXEC Usp_GetAll_RequirementFeedbackStatusMaster @RoleID=30
*/
-- =============================================

@SearchString VARCHAR(100) = NULL,
@OrderBy      VARCHAR(100) = 'RequirementFeedbackStatusMasterId',
@SortBy       INT          = 0,
@RoleID       INT          = 0,
@Flag         INT          = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
			DECLARE @CompanyUserTypeID INT = 0; --Changed by Nevish for Role based access
			 SELECT @CompanyUserTypeID = CompanyUserTypeID
			 FROM RoleMaster WITH (NOLOCK)
			 WHERE RoleID = @RoleID;

             SELECT RequirementFeedbackStatusMasterId,
                    RequirementFeedbackStatusText
             FROM RequirementFeedbackStatusMaster WITH (NOLOCK)
             WHERE(@SearchString <> ''
                   AND @SearchString IS NOT NULL
                   AND (RequirementFeedbackStatusText LIKE '%'+@SearchString+'%')
                   OR (@SearchString IS NULL
                       OR @SearchString = '')
                   AND 1 = 1)
                  AND ((@RoleID = 0
                        AND 1 = 1)
                       --OR (@RoleID = 7 --Changed by Nevish for Role based access
                       OR (@CompanyUserTypeID = 2
                           AND (@Flag = 0
                                AND RequirementFeedbackStatusMasterId IN(4, 5)))
             --OR (@RoleID <> 7 --Changed by Nevish for Role based access
             OR (@CompanyUserTypeID <> 2
                 AND (@Flag = 0
                      AND RequirementFeedbackStatusMasterId IN(2, 3))
             OR (@Flag = 1
                 AND RequirementFeedbackStatusMasterId IN(2, 3, 6))))
             ORDER BY CASE
                          WHEN @OrderBy = 'RequirementFeedbackStatusMasterId'
                               AND @SortBy = 1
                          THEN RequirementFeedbackStatusMasterId
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'RequirementFeedbackStatusMasterId'
                               AND @SortBy = 0
                          THEN RequirementFeedbackStatusMasterId
                      END ASC;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

