
CREATE PROCEDURE [Usp_SC_GetAll_CompanyMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 19-01-2016
-- Description	: Get All Record of dbo.CompanyMaster
--Parameters	: Exec Usp_SC_GetAll_CompanyMaster @UserID = 2
-- =============================================
@PageNo            INT          = 1,
@PageSize          INT          = 0,
@SearchString      VARCHAR(100) = NULL,
@OrderBy           VARCHAR(50)  = 'CompanyCode',
@SortBy            BIT          = 0, --Asc=0 ,desc=1
@CompanyID         INT          = 1,
@UserID            INT          = 0,
@Flag              INT          = 0,
@IncludeActiveOnly BIT          = 0, --Added by Drashti Patel on 2nd March 2020
@IncludeInActive   BIT          = 0 --Added by Sandip Patel on 2nd March 2020

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @IsKellyUser BIT= 0, @KellyUserID INT= 6300;
             IF @UserID > 0
                 BEGIN
                     SET @IsKellyUser = CASE
                                            WHEN @UserID = @KellyUserID
                                                 AND EXISTS
                     (
                         SELECT 1
                         FROM UserMaster WITH (NOLOCK)
                         WHERE UserID = @UserID
                     )
                                            THEN 1
                                            ELSE 0
                                        END;
                 END;
             IF @Flag = 0
                 BEGIN
                     IF(@PageSize = 0)
                         BEGIN
                             SELECT @PageSize = COUNT(0)
                             FROM CompanyMaster WITH (NOLOCK);
                         END;
                     DECLARE @firstRecord INT;
                     SET @firstRecord = (@pageNo - 1) * @pageSize;
                     SELECT cm.CompanyID,
                            cm.CompanyCode,
                            cm.CompanyName,
                            cm.IsActive,
                            cw.CompanyWebsiteID,
                            cw.CompanyWebsiteText,
                     (
                         SELECT TOP (1) Address1
                         FROM CompanyContactTxn CCT WITH (NOLOCK)
                              LEFT JOIN vw_SC_AddressDetail vwa ON vwa.AddressID = CCT.AddressID
                         WHERE CCT.CompanyID = cm.CompanyID
                     ) AS Address,
                     (
                         SELECT TOP (1) StateName
                         FROM CompanyContactTxn CCT WITH (NOLOCK)
                              LEFT JOIN vw_SC_AddressDetail vwa ON vwa.AddressID = CCT.AddressID
                         WHERE CCT.CompanyID = cm.CompanyID
                     ) AS StateName,
                     (
                         SELECT TOP (1) CityName
                         FROM CompanyContactTxn CCT WITH (NOLOCK)
                              LEFT JOIN vw_SC_AddressDetail vwa ON vwa.AddressID = CCT.AddressID
                         WHERE CCT.CompanyID = cm.CompanyID
                     ) AS CityName,
                     (
                         SELECT TOP (1) ZIPCode
                         FROM CompanyContactTxn CCT WITH (NOLOCK)
                              LEFT JOIN vw_SC_AddressDetail vwa ON vwa.AddressID = CCT.AddressID
                         WHERE CCT.CompanyID = cm.CompanyID
                     ) AS ZIPCode,
                            COUNT(0) OVER() AS TotalCount,
                            ISNULL(CM.IsVerify, 0) IsVerify,
                            cm.RCIUserID AS UserID,
                     (
                         SELECT TOP 1 DisplayUserName
					                         FROM UserMaster WITH (NOLOCK)
                         WHERE UserID = cm.VerifyBy
                     ) AS VerifyBy,
                            CASE
                       WHEN cm.CreatedBy = 0
                                --THEN 'Self'
								THEN (SELECT TOP 1 ContactPersonName
                         FROM CompanyContactTxn WITH (NOLOCK)
                         WHERE CompanyID = cm.CompanyID)
                                ELSE
                     (
                         SELECT TOP 1 DisplayUserName
                         FROM UserMaster WITH (NOLOCK)
                         WHERE UserID = cm.CreatedBy
                     )
                            END AS CreatedBy,
							cm.CreatedDate,
							cm.VerifyDate AS VerifiedDate
                     FROM CompanyMaster cm WITH (NOLOCK)
                          LEFT OUTER JOIN CompanyWebsite cw WITH (NOLOCK) ON cm.CompanyID = cw.CompanyID
                     WHERE(@IsKellyUser = 0
                           AND ((@CompanyID <> 1
                                 AND cm.CompanyID = @CompanyID)
                                OR (@CompanyID = 1
                                    AND 1 = 1))
                           OR (@IsKellyUser = 1
                               AND cm.CompanyID IN(3871, 3872)))
                          AND --CM.IsActive = 1	AND 
                          (((@SearchString <> ''
                             AND @SearchString IS NOT NULL)
                            AND cm.CompanyName LIKE '%'+@SearchString+'%')
                           OR ((@SearchString IS NULL
                                OR @SearchString = '')
                               AND (1 = 1)))
                          AND ((@IncludeActiveOnly = 1
                                AND cm.IsActive = 1)
                               OR (@IncludeActiveOnly = 0
                                   AND 1 = 1))--Added by Drashti Patel on 2nd March 2020
                          AND ((@IncludeInActive = 1
                                AND 1 = 1)
                               OR (@IncludeInActive = 0
                                   AND cm.IsActive = 1))--Added by Sandip Patel for Include Inactive Support Provider.							
                     ORDER BY CASE
                                  WHEN @OrderBy = 'CompanyID'
                                       AND @SortBy = 0
                                  THEN cm.CompanyID
                              END ASC,
                              CASE
                                  WHEN @OrderBy = 'CompanyID'
                                       AND @SortBy = 1
                                  THEN cm.CompanyID
                              END DESC,
                              CASE
                                  WHEN @OrderBy = 'CompanyCode'
                                       AND @SortBy = 0
                                  THEN cm.CompanyCode
                              END ASC,
                              CASE
                                  WHEN @OrderBy = 'CompanyCode'
                                       AND @SortBy = 1
                                  THEN cm.CompanyCode
                              END DESC,
                              CASE
                                  WHEN @OrderBy = 'CompanyName'
                                       AND @SortBy = 0
                                  THEN cm.CompanyName
                              END ASC,
                              CASE
                                  WHEN @OrderBy = 'CompanyName'
                                       AND @SortBy = 1
                                  THEN cm.CompanyName
                              END DESC,
                              CASE
                                  WHEN @OrderBy = 'IsActive'
                                       AND @SortBy = 0
                                  THEN cm.IsActive
                              END ASC,
                              CASE
                                  WHEN @OrderBy = 'IsActive'
                                       AND @SortBy = 1
                                  THEN cm.IsActive
                              END DESC
                     OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY
                     OPTION(RECOMPILE);
                 END;
             ELSE
                 BEGIN
                     SELECT cm.CompanyID,
                            cm.CompanyCode,
                            cm.CompanyName,
                            cm.IsActive,
                            cw.CompanyWebsiteID,
                            cw.CompanyWebsiteText,
                     (
                         SELECT TOP (1) Address1
                         FROM CompanyContactTxn CCT WITH (NOLOCK)
                              LEFT JOIN vw_SC_AddressDetail vwa ON vwa.AddressID = CCT.AddressID
                         WHERE CCT.CompanyID = cm.CompanyID
                     ) AS Address,
                     (
                         SELECT TOP (1) StateName
                         FROM CompanyContactTxn CCT WITH (NOLOCK)
                              LEFT JOIN vw_SC_AddressDetail vwa ON vwa.AddressID = CCT.AddressID
                         WHERE CCT.CompanyID = cm.CompanyID
                     ) AS StateName,
                     (
                         SELECT TOP (1) CityName
                         FROM CompanyContactTxn CCT WITH (NOLOCK)
                              LEFT JOIN vw_SC_AddressDetail vwa ON vwa.AddressID = CCT.AddressID
                         WHERE CCT.CompanyID = cm.CompanyID
                     ) AS CityName,
                     (
                         SELECT TOP (1) ZIPCode
                         FROM CompanyContactTxn CCT WITH (NOLOCK)
                              LEFT JOIN vw_SC_AddressDetail vwa ON vwa.AddressID = CCT.AddressID
                         WHERE CCT.CompanyID = cm.CompanyID
                     ) AS ZIPCode,
                            COUNT(0) OVER() AS TotalCount,
                            ISNULL(CM.IsVerify, 0) IsVerify,
					   cm.RCIUserID AS UserID,
                     (
                         SELECT TOP 1 DisplayUserName
					                         FROM UserMaster WITH (NOLOCK)
                         WHERE UserID = cm.VerifyBy
                     ) AS VerifyBy,
                            CASE
                                WHEN cm.CreatedBy = 0
                                --THEN 'Self'
								THEN (SELECT TOP 1 ContactPersonName
                         FROM CompanyContactTxn WITH (NOLOCK)
                         WHERE CompanyID = cm.CompanyID)
                                ELSE
                     (
                         SELECT TOP 1 DisplayUserName
                         FROM UserMaster WITH (NOLOCK)
                         WHERE UserID = cm.CreatedBy
                     )
                            END AS CreatedBy,
							cm.CreatedDate,
							cm.VerifyDate AS VerifiedDate
                     FROM CompanyMaster cm WITH (NOLOCK)
                          LEFT OUTER JOIN CompanyWebsite cw WITH (NOLOCK) ON cm.CompanyID = cw.CompanyID
                     WHERE(@IsKellyUser = 0
                           AND ((@CompanyID <> 1
                                 AND cm.CompanyID = @CompanyID)
                                OR (@CompanyID = 1
                                    AND 1 = 1))
                           OR (@IsKellyUser = 1
                               AND cm.CompanyID IN(3871, 3872)))
                          AND --CM.IsActive = 1	AND 
                          (((@SearchString <> ''
                             AND @SearchString IS NOT NULL)
                            AND cm.CompanyName LIKE '%'+@SearchString+'%')
                           OR ((@SearchString IS NULL
                                OR @SearchString = '')
                               AND (1 = 1)))
                          AND ((@IncludeActiveOnly = 1
                                AND cm.IsActive = 1)
                      OR (@IncludeActiveOnly = 0
                                   AND 1 = 1)) --Added by Drashti Patel on 2nd March 2020;
                          AND ((@IncludeInActive = 1
                                AND 1 = 1)
                               OR (@IncludeInActive = 0
                                   AND cm.IsActive = 1));--Added by Sandip Patel for Include Inactive Support Provider.

                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

